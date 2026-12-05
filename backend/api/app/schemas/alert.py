from pydantic import BaseModel, Field, AliasChoices, field_validator


class AlertCreate(BaseModel):
    lat: float
    lng: float
    accuracy_m: float | None = None
    captured_at: str | None = None
    client_token: str | None = Field(default=None, max_length=128, validation_alias=AliasChoices("client_token", "token"))
    contact: dict[str, str] | str | None = None  # optional, consented only (e.g. nickname/phone)

    @field_validator("contact", mode="before")
    @classmethod
    def normalize_contact(cls, v):
        if isinstance(v, str):
            v = v.strip()
            return {"phone": v} if v else None
        return v


class AlertOut(BaseModel):
    code: str
    status: str
    is_fictional: bool = True


class AlertLocationUpdate(BaseModel):
    lat: float
    lng: float
    accuracy_m: float | None = None
    captured_at: str | None = None


class AlertStatusUpdate(BaseModel):
    status: str


class DispatchAlertOut(BaseModel):
    id: int
    code: str
    lat: float | None
    lng: float | None
    accuracy_m: float | None
    status: str
    created_at: str
    updated_at: str
    contact: dict[str, str] | None = None
