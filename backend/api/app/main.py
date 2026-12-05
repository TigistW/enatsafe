from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.core.config import settings
from app.core.rate_limit import RateLimitMiddleware
from app.core.body_limit import BodySizeLimitMiddleware
from app.core.logging_filters import install_access_log_filters
from app.routers import health, services, referrals, provider, chat, transcribe, alerts, dispatch

app = FastAPI(title=settings.app_name)

install_access_log_filters()

# Privacy/abuse hardening
app.add_middleware(BodySizeLimitMiddleware, max_bytes=2 * 1024 * 1024)
app.add_middleware(RateLimitMiddleware)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(Exception)
async def safe_exception_handler(request: Request, exc: Exception):
    # Never log/return request bodies or sensitive content.
    return JSONResponse(status_code=500, content={"detail": "Internal server error"})


app.include_router(health.router)
app.include_router(services.router)
app.include_router(referrals.router)
app.include_router(provider.router)
app.include_router(chat.router)
app.include_router(transcribe.router)
app.include_router(alerts.router)
app.include_router(dispatch.router)
