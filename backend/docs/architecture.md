# EnatSafe Backend (Demo)

## Components
- FastAPI app (`api/app`)
- PostgreSQL (+ pgvector image in docker-compose for RAG extension readiness)
- Knowledge base markdown guides (`knowledge/en`, `knowledge/am`)

## Key privacy choices
- No analytics/crash reporters/ad SDKs/third-party trackers.
- No request-body/IP/chat content logging.
- `/chat`, `/transcribe`, `/referrals`, `/alerts` excluded from access logs; uvicorn started with `--no-access-log` in Docker.
- Referral consented fields encrypted at rest (Fernet key from env).
- Alert coordinates encrypted at rest; coordinates purged after retention window by cleanup job.
- Survivor referral status endpoint returns status only.

## Emergency alert
- `POST /alerts` creates alert (supports `client_token` for idempotency).
- `POST /alerts/{code}/location` accepts updates only while open and within 30-minute window.
- `POST /alerts/{code}/cancel` cancels alert.
- Dispatch adapter (`app/services/dispatch.py`) publishes to in-process SSE stream; real SMS/hotline integrations can implement same interface.
- Dispatcher API requires dispatcher/admin JWT role.

## Demo data
All services/referrals/accounts/knowledge are fictional (`verified: false`).
