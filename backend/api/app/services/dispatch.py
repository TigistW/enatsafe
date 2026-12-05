from __future__ import annotations

import asyncio
import json
from dataclasses import dataclass, asdict
from datetime import datetime, timezone
from typing import Any

# Dispatch adapter: demo implementation pushes to in-process subscribers (SSE).
# Real SMS/hotline integrations must go behind the same interface.


@dataclass
class DispatchEvent:
    type: str
    alert_id: int
    code: str
    status: str
    lat: float | None = None
    lng: float | None = None
    accuracy_m: float | None = None
    ts: str = ""


class DispatchNotifier:
    def __init__(self) -> None:
        self._subscribers: list[asyncio.Queue[str]] = []

    def subscribe(self) -> asyncio.Queue[str]:
        q: asyncio.Queue[str] = asyncio.Queue()
        self._subscribers.append(q)
        return q

    def unsubscribe(self, q: asyncio.Queue[str]) -> None:
        try:
            self._subscribers.remove(q)
        except ValueError:
            pass

    def _publish(self, event: DispatchEvent) -> None:
        if not event.ts:
            event.ts = datetime.now(timezone.utc).isoformat()
        msg = json.dumps(asdict(event), ensure_ascii=False)
        for q in list(self._subscribers):
            try:
                q.put_nowait(msg)
            except Exception:
                pass

    # adapter method required by task
    def notify_police(self, alert: Any, lat: float | None = None, lng: float | None = None) -> None:
        self._publish(
            DispatchEvent(
                type="alert.created",
                alert_id=alert.id,
                code=alert.code,
                status=alert.status,
                lat=lat,
                lng=lng,
                accuracy_m=alert.accuracy_m,
            )
        )

    def notify(self, alert: Any, lat: float | None = None, lng: float | None = None) -> None:
        self.notify_police(alert, lat=lat, lng=lng)

    def notify_location_update(self, alert: Any, lat: float | None = None, lng: float | None = None) -> None:
        self._publish(
            DispatchEvent(
                type="alert.location",
                alert_id=alert.id,
                code=alert.code,
                status=alert.status,
                lat=lat,
                lng=lng,
                accuracy_m=alert.accuracy_m,
            )
        )

    def notify_status_change(self, alert: Any) -> None:
        self._publish(
            DispatchEvent(
                type="alert.status",
                alert_id=alert.id,
                code=alert.code,
                status=alert.status,
                lat=None,
                lng=None,
                accuracy_m=alert.accuracy_m,
            )
        )


dispatch_notifier = DispatchNotifier()
