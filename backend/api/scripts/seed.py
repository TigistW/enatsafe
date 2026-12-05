import json
from pathlib import Path

from sqlalchemy.orm import Session

import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from app.core.db import SessionLocal, engine, Base
from app.core.security import hash_password, hash_referral_code, encrypt_text
from app.models import Service, Provider, Referral
from app.services.rag import ingest_knowledge

ROOT = Path(__file__).resolve().parents[1]
MOCK = ROOT / "mock_data"


def load_json(name: str):
    p = MOCK / name
    if not p.exists():
        return None
    return json.loads(p.read_text(encoding="utf-8"))


def seed(db: Session):
    services_data = load_json("services.json") or []
    demo = load_json("demo.json") or {}

    external_to_id = {}
    for s in services_data:
        existing = db.query(Service).filter(Service.external_id == s["id"]).first()
        if existing:
            external_to_id[s["id"]] = existing.id
            continue
        obj = Service(
            external_id=s["id"],
            type=s["type"],
            name_en=s["name_en"],
            name_am=s.get("name_am"),
            lat=s["lat"],
            lng=s["lng"],
            phone=s.get("phone"),
            hours=s.get("hours"),
            languages=",".join(s.get("languages", [])),
            cost=s.get("cost"),
            verified=False,
            verified_at=None,
            is_fictional=True,
        )
        db.add(obj)
        db.flush()
        external_to_id[s["id"]] = obj.id

    providers_data = load_json("providers.json") or demo.get("providers", [])
    for p in providers_data:
        existing = db.query(Provider).filter(Provider.username == p["username"]).first()
        if existing:
            continue
        service_id = external_to_id.get(p.get("service_external_id")) if p.get("service_external_id") else None
        db.add(
            Provider(
                username=p["username"],
                password_hash=hash_password(p["password"]),
                service_id=service_id,
                role=p.get("role", "provider"),
                is_active=p.get("is_active", True),
                is_demo=p.get("is_demo", True),
            )
        )

    for r in demo.get("referrals", []):
        code_hash = hash_referral_code(r["code"])
        existing = db.query(Referral).filter(Referral.code_hash == code_hash).first()
        if existing:
            continue
        service_id = external_to_id.get(r["service_external_id"])
        if not service_id:
            continue
        fields = r.get("consented_fields", {})
        db.add(
            Referral(
                code_hash=code_hash,
                service_id=service_id,
                consented_fields_encrypted=encrypt_text(json.dumps(fields, ensure_ascii=False)) if fields else None,
                status=r.get("status", "sent"),
                is_demo=True,
            )
        )

    db.commit()

    # best-effort knowledge ingestion for pgvector
    try:
        ingest_knowledge(db, langs=("en", "am"))
    except Exception:
        db.rollback()


def main():
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        seed(db)
        print("Seed complete.")
    finally:
        db.close()


if __name__ == "__main__":
    main()
