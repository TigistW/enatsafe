from pydantic import BaseModel


class ServiceOut(BaseModel):
    id: int
    type: str
    name: str
    name_am: str | None = None
    lat: float
    lng: float
    phone: str | None = None
    hours: str | None = None
    languages: list[str] = []
    cost: str | None = None
    verified: bool = False
    is_fictional: bool = True
    distance_km: float | None = None

    class Config:
        from_attributes = True
