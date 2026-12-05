from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import field_validator


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "EnatSafe API"
    env: str = "dev"
    debug: bool = False
    database_url: str = "postgresql+psycopg2://enatsafe:enatsafe@localhost:5432/enatsafe"
    secret_key: str = "change-me-in-env"
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 60
    field_encryption_key: str = ""
    cors_origins: str = "http://localhost:3000,http://localhost:5173"
    rate_limit_per_minute: int = 60
    referral_retention_days: int = 30
    alert_location_retention_hours: int = 24
    emergency_number: str = "[EMERGENCY NUMBER]"
    knowledge_dir: str = "/knowledge"

    # Optional LLM (Groq). If unset, chat falls back to local knowledge excerpt.
    groq_api_key: str = ""
    groq_model: str = "openai/gpt-oss-20b"
    groq_base_url: str = "https://api.groq.com/openai/v1"
    groq_timeout_seconds: int = 20
    chat_max_history_messages: int = 10
    groq_whisper_model: str = "whisper-large-v3-turbo"

    @field_validator("cors_origins")
    @classmethod
    def strip_origins(cls, v: str) -> str:
        return v.strip()

    @field_validator("database_url")
    @classmethod
    def normalize_database_url(cls, v: str) -> str:
        # Render/Heroku sometimes provide postgres://
        if v.startswith("postgres://"):
            return "postgresql+psycopg2://" + v[len("postgres://"):]
        if v.startswith("postgresql://"):
            return "postgresql+psycopg2://" + v[len("postgresql://"):]
        return v

    @property
    def cors_origin_list(self) -> list[str]:
        raw = [o.strip() for o in self.cors_origins.split(",") if o.strip()]
        if "*" in raw:
            return ["*"]
        return raw


settings = Settings()
