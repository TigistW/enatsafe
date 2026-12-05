from pydantic import BaseModel, Field


class ChatHistoryItem(BaseModel):
    role: str = Field(pattern="^(user|assistant)$")
    content: str = Field(min_length=1, max_length=2000)


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=2000)
    language: str | None = None
    history: list[ChatHistoryItem] = Field(default_factory=list)
    lat: float | None = None
    lng: float | None = None


class RecommendedService(BaseModel):
    id: int
    type: str
    name: str
    name_am: str | None = None
    phone: str | None = None
    hours: str | None = None
    lat: float
    lng: float
    distance_km: float | None = None
    verified: bool = False
    is_fictional: bool = True


class ChatResponse(BaseModel):
    answer: str
    suggested_service_types: list[str]
    emergency: bool
    emergency_contacts: list[dict[str, str]]
    from_knowledge_base: bool
    recommended_services: list[RecommendedService] = Field(default_factory=list)
    is_fictional: bool = True
