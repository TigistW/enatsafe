from typing import Any
from pydantic import BaseModel, Field


class ReferralCreate(BaseModel):
    service_id: int | str
    consented_fields: dict[str, Any] = Field(default_factory=dict)
    # only explicitly consented fields should be sent by client


class ReferralCreatedOut(BaseModel):
    reference_code: str
    status: str
    is_fictional: bool = True


class ReferralStatusOut(BaseModel):
    status: str
    is_fictional: bool = True


class ProviderReferralOut(BaseModel):
    id: int
    service_id: int
    status: str
    consented_fields: dict[str, str]
    created_at: str
    updated_at: str


class ReferralStatusUpdate(BaseModel):
    status: str
