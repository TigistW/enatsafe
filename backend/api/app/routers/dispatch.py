import json
from fastapi import APIRouter, Depends, HTTPException, Request
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.core.deps import require_role
from app.core.security import decrypt_text
from app.models.alert import Alert
from app.schemas.alert import AlertStatusUpdate, DispatchAlertOut
from app.services.dispatch import dispatch_notifier

router = APIRouter(prefix="/dispatch", tags=["dispatch"])

ALLOWED_STATUSES = {"received", "acknowledged", "dispatched", "closed", "cancelled"}


def _dec(v: str | None):
    if not v:
        return None
    try:
        return float(decrypt_text(v))
    except Exception:
        return None


@router.get("/alerts", response_model=list[DispatchAlertOut])
def list_alerts(
    db: Session = Depends(get_db),
    _user=Depends(require_role("dispatcher", "admin")),
):
    alerts = db.query(Alert).order_by(Alert.created_at.desc()).limit(200).all()
    out = []
    for a in alerts:
        contact = None
        if a.contact_encrypted:
            try:
                contact = json.loads(decrypt_text(a.contact_encrypted) or "null")
            except Exception:
                contact = None
        # Only expose coordinates to authorized dispatcher role.
        out.append(
            DispatchAlertOut(
                id=a.id,
                code=a.code,
                lat=_dec(a.lat_enc),
                lng=_dec(a.lng_enc),
                accuracy_m=a.accuracy_m,
                status=a.status,
                created_at=a.created_at.isoformat(),
                updated_at=a.updated_at.isoformat() if a.updated_at else a.created_at.isoformat(),
                contact=contact,
            )
        )
    return out


@router.patch("/alerts/{alert_id}/status")
def update_alert_status(
    alert_id: int,
    payload: AlertStatusUpdate,
    db: Session = Depends(get_db),
    _user=Depends(require_role("dispatcher", "admin")),
):
    if payload.status not in ALLOWED_STATUSES:
        raise HTTPException(status_code=400, detail="Invalid status")
    alert = db.query(Alert).filter(Alert.id == alert_id).first()
    if not alert:
        raise HTTPException(status_code=404, detail="Alert not found")
    alert.status = payload.status
    if payload.status in {"closed", "cancelled"}:
        from datetime import datetime, timezone
        alert.closed_at = datetime.now(timezone.utc)
    db.add(alert)
    db.commit()
    db.refresh(alert)
    dispatch_notifier.notify_status_change(alert)
    return {"id": alert.id, "status": alert.status}


@router.get("/stream")
async def stream_alerts(request: Request, _user=Depends(require_role("dispatcher", "admin"))):
    # SSE stream for dispatcher page
    q = dispatch_notifier.subscribe()

    async def event_gen():
        try:
            # initial ping
            yield "event: ping\ndata: {}\n\n"
            while True:
                if await request.is_disconnected():
                    break
                try:
                    msg = await q.get()
                    yield f"data: {msg}\n\n"
                except Exception:
                    break
        finally:
            dispatch_notifier.unsubscribe(q)

    return StreamingResponse(event_gen(), media_type="text/event-stream")
