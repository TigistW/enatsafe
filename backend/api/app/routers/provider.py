import json
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.core.deps import get_current_provider
from app.core.security import create_access_token, decrypt_text, verify_password
from app.models.provider import Provider
from app.models.referral import Referral
from app.schemas.provider import LoginRequest, TokenOut
from app.schemas.referral import ProviderReferralOut, ReferralStatusUpdate

router = APIRouter(prefix="/provider", tags=["provider"])

ALLOWED_STATUSES = {"sent", "seen", "appointment_offered", "closed"}


@router.post("/login", response_model=TokenOut)
def login(payload: LoginRequest, db: Session = Depends(get_db)):
    provider = db.query(Provider).filter(Provider.username == payload.username).first()
    if not provider or not verify_password(payload.password, provider.password_hash):
        # do not reveal which part failed
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
    token = create_access_token(subject=provider.username, role=provider.role, service_id=provider.service_id)
    return TokenOut(access_token=token, role=provider.role, service_id=provider.service_id)


@router.get("/referrals", response_model=list[ProviderReferralOut])
def list_referrals(
    db: Session = Depends(get_db),
    provider: Provider = Depends(get_current_provider),
):
    if provider.role not in {"provider", "admin"}:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Forbidden")
    q = db.query(Referral)
    if provider.role == "provider":
        if provider.service_id is None:
            return []
        q = q.filter(Referral.service_id == provider.service_id)
    referrals = q.order_by(Referral.created_at.desc()).all()

    out: list[ProviderReferralOut] = []
    for r in referrals:
        fields = {}
        if r.consented_fields_encrypted:
            try:
                fields = json.loads(decrypt_text(r.consented_fields_encrypted) or "{}")
            except Exception:
                fields = {}
        out.append(
            ProviderReferralOut(
                id=r.id,
                service_id=r.service_id,
                status=r.status,
                consented_fields=fields,
                created_at=r.created_at.isoformat(),
                updated_at=r.updated_at.isoformat() if r.updated_at else r.created_at.isoformat(),
            )
        )
    return out


@router.patch("/referrals/{referral_id}/status")
def update_referral_status(
    referral_id: int,
    payload: ReferralStatusUpdate,
    db: Session = Depends(get_db),
    provider: Provider = Depends(get_current_provider),
):
    if provider.role not in {"provider", "admin"}:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Forbidden")
    if payload.status not in ALLOWED_STATUSES:
        raise HTTPException(status_code=400, detail="Invalid status")
    referral = db.query(Referral).filter(Referral.id == referral_id).first()
    if not referral:
        raise HTTPException(status_code=404, detail="Referral not found")
    if provider.role == "provider" and referral.service_id != provider.service_id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Forbidden")
    referral.status = payload.status
    db.add(referral)
    db.commit()
    db.refresh(referral)
    return {"id": referral.id, "status": referral.status}
