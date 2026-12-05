from datetime import datetime, timedelta, timezone
import base64
import hashlib
import hmac
import secrets
from typing import Any

from app.core.config import settings

# Password hashing: prefer bcrypt if available, else PBKDF2-HMAC (demo-safe fallback).
try:
    import bcrypt  # type: ignore

    def hash_password(password: str) -> str:
        return bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()

    def verify_password(password: str, hashed: str) -> bool:
        try:
            return bcrypt.checkpw(password.encode(), hashed.encode())
        except Exception:
            return False
except Exception:
    def hash_password(password: str) -> str:
        salt = secrets.token_hex(16)
        dk = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), 200_000)
        return f"pbkdf2${salt}${dk.hex()}"

    def verify_password(password: str, hashed: str) -> bool:
        try:
            scheme, salt, hexd = hashed.split("$", 2)
            if scheme != "pbkdf2":
                return False
            dk = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), 200_000)
            return hmac.compare_digest(dk.hex(), hexd)
        except Exception:
            return False


# JWT: prefer PyJWT.
try:
    import jwt as pyjwt  # PyJWT
    _JWTError = Exception
except Exception:  # pragma: no cover
    pyjwt = None
    _JWTError = Exception


def create_access_token(subject: str, role: str, service_id: int | None = None) -> str:
    expire = datetime.now(timezone.utc) + timedelta(minutes=settings.access_token_expire_minutes)
    payload: dict[str, Any] = {"sub": subject, "role": role, "exp": expire}
    if service_id is not None:
        payload["service_id"] = service_id
    if pyjwt is None:
        raise RuntimeError("JWT library not available")
    return pyjwt.encode(payload, settings.secret_key, algorithm=settings.jwt_algorithm)


def decode_access_token(token: str) -> dict[str, Any] | None:
    if pyjwt is None:
        return None
    try:
        return pyjwt.decode(token, settings.secret_key, algorithms=[settings.jwt_algorithm])
    except Exception:
        return None


# Field encryption: Fernet when available; fallback to XOR+HMAC stream (demo-only) to avoid plaintext.
try:
    from cryptography.fernet import Fernet, InvalidToken  # type: ignore

    def _fernet() -> Fernet:
        key = settings.field_encryption_key.strip()
        if key:
            try:
                # may already be a fernet key
                return Fernet(key.encode())
            except Exception:
                derived = base64.urlsafe_b64encode(hashlib.sha256(key.encode()).digest())
                return Fernet(derived)
        derived = base64.urlsafe_b64encode(hashlib.sha256((settings.secret_key + ":field").encode()).digest())
        return Fernet(derived)

    def encrypt_text(value: str) -> str:
        return _fernet().encrypt(value.encode()).decode()

    def decrypt_text(value: str) -> str:
        try:
            return _fernet().decrypt(value.encode()).decode()
        except InvalidToken:
            return ""
except Exception:
    def _key() -> bytes:
        src = (settings.field_encryption_key or (settings.secret_key + ":field")).encode()
        return hashlib.sha256(src).digest()

    def encrypt_text(value: str) -> str:
        data = value.encode()
        nonce = secrets.token_bytes(16)
        # simple keystream
        out = bytearray()
        counter = 0
        while len(out) < len(data):
            block = hashlib.sha256(_key() + nonce + counter.to_bytes(4, "big")).digest()
            out.extend(block)
            counter += 1
        ct = bytes(a ^ b for a, b in zip(data, out))
        mac = hmac.new(_key(), nonce + ct, hashlib.sha256).hexdigest()
        blob = base64.urlsafe_b64encode(nonce + ct).decode() + "." + mac
        return blob

    def decrypt_text(value: str) -> str:
        try:
            b64, mac = value.rsplit(".", 1)
            raw = base64.urlsafe_b64decode(b64.encode())
            nonce, ct = raw[:16], raw[16:]
            expected = hmac.new(_key(), nonce + ct, hashlib.sha256).hexdigest()
            if not hmac.compare_digest(expected, mac):
                return ""
            out = bytearray()
            counter = 0
            while len(out) < len(ct):
                block = hashlib.sha256(_key() + nonce + counter.to_bytes(4, "big")).digest()
                out.extend(block)
                counter += 1
            data = bytes(a ^ b for a, b in zip(ct, out))
            return data.decode()
        except Exception:
            return ""


def generate_referral_code() -> str:
    alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    part1 = "".join(secrets.choice(alphabet) for _ in range(3))
    part2 = "".join(secrets.choice(alphabet) for _ in range(3))
    return f"{part1}-{part2}"


def hash_referral_code(code: str) -> str:
    normalized = code.strip().upper()
    return hmac.new(settings.secret_key.encode(), normalized.encode(), hashlib.sha256).hexdigest()


def generate_alert_code() -> str:
    alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    return "A-" + "".join(secrets.choice(alphabet) for _ in range(6))
