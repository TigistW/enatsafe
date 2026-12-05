import math
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.models.service import Service
from app.schemas.service import ServiceOut

router = APIRouter(prefix="/services", tags=["services"])


def haversine_km(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    r = 6371.0
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dl = math.radians(lon2 - lon1)
    a = math.sin(dphi / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


@router.get("", response_model=list[ServiceOut])
def list_services(
    type: str | None = Query(default=None),
    lat: float | None = Query(default=None),
    lng: float | None = Query(default=None),
    db: Session = Depends(get_db),
):
    q = db.query(Service)
    if type:
        q = q.filter(Service.type == type)
    services = q.all()

    results: list[ServiceOut] = []
    for s in services:
        distance = None
        if lat is not None and lng is not None:
            distance = round(haversine_km(lat, lng, s.lat, s.lng), 3)
        langs = [x.strip() for x in (s.languages or "").split(",") if x.strip()]
        results.append(
            ServiceOut(
                id=s.id,
                type=s.type,
                name=s.name_en,
                name_am=s.name_am,
                lat=s.lat,
                lng=s.lng,
                phone=s.phone,
                hours=s.hours,
                languages=langs,
                cost=s.cost,
                verified=s.verified,
                is_fictional=s.is_fictional,
                distance_km=distance,
            )
        )

    if lat is not None and lng is not None:
        results.sort(key=lambda x: (x.distance_km is None, x.distance_km))
    else:
        results.sort(key=lambda x: (x.type, x.name))
    return results
