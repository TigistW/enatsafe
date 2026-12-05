import math
from sqlalchemy.orm import Session

from app.models.service import Service

TYPE_KEYWORDS = {
    "health": ["health", "clinic", "hospital", "doctor", "medical", "injury", "rape", "raped", "ክሊኒክ", "ሆስፒታል", "ህክምና", "ጉዳት"],
    "legal": ["legal", "lawyer", "rights", "report", "police", "court", "ህግ", "መብት", "ጠበቃ", "ፖሊስ", "ሪፖርት"],
    "counselling": ["counselling", "counseling", "counsel", "therapy", "psychosocial", "trauma", "support", "abuse", "unsafe", "ድጋፍ", "ምክር", "ስነ-ልቦና"],
    "shelter": ["shelter", "safe place", "housing", "sleep", "home", "unsafe at home", "መጠለያ", "ደህንነቱ የተጠበቀ", "መኖሪያ"],
    "police": ["police", "officer", "emergency desk", "ፖሊስ"],
}

AREA_HINTS = {
    "addis": ["addis", "ababa", "አዲስ"],
    "bahir": ["bahir", "dar", "ባህር"],
    "adama": ["adama", "አዳማ"],
}


def haversine_km(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    r = 6371.0
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dl = math.radians(lon2 - lon1)
    a = math.sin(dphi / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


def detect_service_types(message: str) -> list[str]:
    m = (message or "").lower()
    found: list[str] = []
    for svc, kws in TYPE_KEYWORDS.items():
        if any(k.lower() in m for k in kws):
            found.append(svc)
    return found


def _area_boost(message: str, service: Service) -> float:
    m = (message or "").lower()
    name = f"{service.name_en or ''} {service.name_am or ''}".lower()
    boost = 0.0
    for _, hints in AREA_HINTS.items():
        if any(h in m for h in hints) and any(h in name for h in hints):
            boost += 0.2
    return boost


def recommend_services(
    db: Session,
    *,
    message: str,
    lat: float | None = None,
    lng: float | None = None,
    limit: int = 3,
    min_score: float = 0.5,
) -> list[dict]:
    types = detect_service_types(message)
    q = db.query(Service)
    if types:
        q = q.filter(Service.type.in_(types))
    services = q.all()
    if not services and types:
        # fall back to all services if no strict type rows found
        services = db.query(Service).all()

    scored: list[tuple[float, Service, float | None]] = []
    for s in services:
        score = 0.0
        if s.type in types:
            score += 1.0
        score += _area_boost(message, s)
        distance = None
        if lat is not None and lng is not None:
            distance = haversine_km(lat, lng, s.lat, s.lng)
            # closer is better; cap influence so type relevance still matters
            score += max(0.0, 0.6 - min(distance, 30.0) / 50.0)
        else:
            # slight default preference for Addis demo services when no location
            if "addis" in (s.name_en or "").lower() or s.lat:
                score += 0.05
        scored.append((score, s, distance))

    scored.sort(key=lambda x: (-x[0], x[2] if x[2] is not None else 9999.0, x[1].name_en))
    out = []
    for score, s, distance in scored:
        if score < min_score and types:
            continue
        out.append({
            "id": s.id,
            "type": s.type,
            "name": s.name_en,
            "name_am": s.name_am,
            "phone": s.phone,
            "hours": s.hours,
            "lat": s.lat,
            "lng": s.lng,
            "distance_km": round(distance, 3) if distance is not None else None,
            "verified": bool(s.verified),
            "is_fictional": bool(s.is_fictional),
        })
        if len(out) >= limit:
            break

    # if no type matched (e.g. generic "hi"), return nothing
    if not types:
        return []
    return out
