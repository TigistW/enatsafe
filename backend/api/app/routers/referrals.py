import json
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.core.security import encrypt_text, generate_referral_code, hash_referral_code
from app.models.referral import Referral
from app.models.service import Service
from app.schemas.referral import ReferralCreate, ReferralCreatedOut, ReferralStatusOut

router = APIRouter(prefix="/referrals", tags=["referrals"])

ALLOWED_CONSENTED_FIELDS = {
    "nickname",
    "phone",
    "preferred_language",
    "preferred_time",
    "note",
    "notes",
    "age_range",
    "contact_method",
    "area",
    "support_needs",
}


def _normalize_consented_fields(raw: dict) -> dict:
    safe: dict[str, object] = {}
    for k, v in (raw or {}).items():
        if k not in ALLOWED_CONSENTED_FIELDS:
            continue
        if isinstance(v, str):
            v = v.strip()
            if v:
                safe[k] = v
        elif isinstance(v, list):
            items = [str(x).strip() for x in v if str(x).strip()]
            if items:
                safe[k] = items
        elif isinstance(v, bool):
            safe[k] = v
    return safe


@router.post("", response_model=ReferralCreatedOut)
def create_referral(payload: ReferralCreate, db: Session = Depends(get_db)):
    raw_id = payload.service_id
    service = None
    if isinstance(raw_id, int) or (isinstance(raw_id, str) and raw_id.strip().isdigit()):
        service = db.query(Service).filter(Service.id == int(raw_id)).first()
    if service is None:
        service = db.query(Service).filter(Service.external_id == str(raw_id)).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service not found")
    service_id = service.id

    safe_fields = _normalize_consented_fields(payload.consented_fields or {})

    # generate unique code
    code = None
    code_hash = None
    for _ in range(10):
        candidate = generate_referral_code()
        candidate_hash = hash_referral_code(candidate)
        exists = db.query(Referral).filter(Referral.code_hash == candidate_hash).first()
        if not exists:
            code = candidate
            code_hash = candidate_hash
            break
    if not code or not code_hash:
        raise HTTPException(status_code=500, detail="Could not generate reference code")

    encrypted = encrypt_text(json.dumps(safe_fields, ensure_ascii=False)) if safe_fields else None
    referral = Referral(
        code_hash=code_hash,
        service_id=service_id,
        consented_fields_encrypted=encrypted,
        status="sent",
        is_demo=True,
    )
    db.add(referral)
    db.commit()
    return ReferralCreatedOut(reference_code=code, status=referral.status, is_fictional=True)


@router.get("/{code}/status", response_model=ReferralStatusOut)
def get_referral_status(code: str, db: Session = Depends(get_db)):
    code_hash = hash_referral_code(code)
    referral = db.query(Referral).filter(Referral.code_hash == code_hash).first()
    if not referral:
        raise HTTPException(status_code=404, detail="Referral not found")
    # IMPORTANT: return status only, never consented fields
    return ReferralStatusOut(status=referral.status, is_fictional=True)
