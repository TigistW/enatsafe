import json
from datetime import datetime, timedelta, timezone
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.db import get_db
from app.core.security import encrypt_text, decrypt_text, generate_alert_code
from app.models.alert import Alert
from app.schemas.alert import AlertCreate, AlertOut, AlertLocationUpdate
from app.services.dispatch import dispatch_notifier

router = APIRouter(prefix="/alerts", tags=["alerts"])

OPEN_STATUSES = {"received", "acknowledged", "dispatched"}
MAX_UPDATE_MINUTES = 30
ALLOWED_CONTACT_FIELDS = {"nickname", "phone"}


def _now():
    return datetime.now(timezone.utc)


def _parse_dt(value: str | None):
    if not value:
        return None
    try:
        dt = datetime.fromisoformat(value.replace("Z", "+00:00"))
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt
    except Exception:
        return None


def _enc_coord(v: float) -> str:
    return encrypt_text(str(v))


def _dec_coord(v: str | None) -> float | None:
    if not v:
        return None
    try:
        return float(decrypt_text(v))
    except Exception:
        return None


@router.post("", response_model=AlertOut)
def create_alert(payload: AlertCreate, db: Session = Depends(get_db)):
    if payload.client_token:
        existing = db.query(Alert).filter(Alert.client_token == payload.client_token).first()
        if existing:
            return AlertOut(code=existing.code, status=existing.status, is_fictional=True)

    code = generate_alert_code()
    for _ in range(5):
        if not db.query(Alert).filter(Alert.code == code).first():
            break
        code = generate_alert_code()

    contact = None
    if payload.contact:
        safe = {k: v for k, v in payload.contact.items() if k in ALLOWED_CONTACT_FIELDS and isinstance(v, str) and v.strip()}
        if safe:
            contact = encrypt_text(json.dumps(safe, ensure_ascii=False))

    alert = Alert(
        code=code,
        client_token=payload.client_token,
        lat_enc=_enc_coord(payload.lat),
        lng_enc=_enc_coord(payload.lng),
        accuracy_m=payload.accuracy_m,
        captured_at=_parse_dt(payload.captured_at) or _now(),
        status="received",
        contact_encrypted=contact,
    )
    db.add(alert)
    db.commit()
    db.refresh(alert)
    dispatch_notifier.notify(alert, lat=payload.lat, lng=payload.lng)
    return AlertOut(code=alert.code, status=alert.status, is_fictional=True)


@router.post("/{code}/location")
def update_alert_location(code: str, payload: AlertLocationUpdate, db: Session = Depends(get_db)):
    alert = db.query(Alert).filter(Alert.code == code).first()
    if not alert:
        raise HTTPException(status_code=404, detail="Alert not found")
    if alert.status not in OPEN_STATUSES:
        raise HTTPException(status_code=409, detail="Alert is not open")
    if alert.created_at:
        created = alert.created_at
        if created.tzinfo is None:
            created = created.replace(tzinfo=timezone.utc)
        if _now() - created > timedelta(minutes=MAX_UPDATE_MINUTES):
            raise HTTPException(status_code=409, detail="Location update window expired")

    alert.lat_enc = _enc_coord(payload.lat)
    alert.lng_enc = _enc_coord(payload.lng)
    alert.accuracy_m = payload.accuracy_m
    alert.captured_at = _parse_dt(payload.captured_at) or _now()
    db.add(alert)
    db.commit()
    dispatch_notifier.notify_location_update(alert, lat=payload.lat, lng=payload.lng)
    return {"status": "ok"}


@router.post("/{code}/cancel", response_model=AlertOut)
def cancel_alert(code: str, db: Session = Depends(get_db)):
    alert = db.query(Alert).filter(Alert.code == code).first()
    if not alert:
        raise HTTPException(status_code=404, detail="Alert not found")
    if alert.status in {"closed", "cancelled"}:
        return AlertOut(code=alert.code, status=alert.status, is_fictional=True)
    alert.status = "cancelled"
    alert.closed_at = _now()
    db.add(alert)
    db.commit()
    db.refresh(alert)
    dispatch_notifier.notify_status_change(alert)
    return AlertOut(code=alert.code, status=alert.status, is_fictional=True)
