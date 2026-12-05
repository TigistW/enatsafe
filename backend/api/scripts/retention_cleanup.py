from datetime import datetime, timedelta, timezone

import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from app.core.config import settings
from app.core.db import SessionLocal
from app.models.alert import Alert
from app.models.referral import Referral


def main():
    db = SessionLocal()
    try:
        now = datetime.now(timezone.utc)
        # purge alert locations after retention window for closed/cancelled alerts
        cutoff = now - timedelta(hours=settings.alert_location_retention_hours)
        alerts = db.query(Alert).filter(
            Alert.status.in_(["closed", "cancelled"]),
            Alert.closed_at != None,  # noqa: E711
            Alert.closed_at < cutoff,
            Alert.location_purged_at == None,  # noqa: E711
        ).all()
        for a in alerts:
            # keep record but remove coordinates
            from app.core.security import encrypt_text
            a.lat_enc = encrypt_text("0.0")
            a.lng_enc = encrypt_text("0.0")
            a.accuracy_m = None
            a.location_purged_at = now
            db.add(a)

        # delete old referrals (demo retention)
        ref_cutoff = now - timedelta(days=settings.referral_retention_days)
        db.query(Referral).filter(Referral.created_at < ref_cutoff).delete(synchronize_session=False)

        db.commit()
        print("Retention cleanup complete.")
    finally:
        db.close()


if __name__ == "__main__":
    main()
