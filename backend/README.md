# EnatSafe Backend

FastAPI backend for EnatSafe (demo prototype). All content is fictional (`verified: false`). Emergency number placeholder: `[EMERGENCY NUMBER]`.

## Structure
- `api/` - FastAPI app, scripts, tests, Docker setup
- `docs/` - backend docs
- `knowledge/` - assistant knowledge base (EN/AM, fictional demo content)
- `EnatSafe Backend Task List (FastAPI) (1).pdf` - task reference

## Run (one command)

```bash
cd api && cp -n .env.example .env && docker compose up --build
```

API: http://localhost:8000  
Health: http://localhost:8000/health

## Local dev (without Docker)

```bash
cd api
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp -n .env.example .env
# set DATABASE_URL to a local Postgres
alembic upgrade head
python scripts/seed.py
uvicorn app.main:app --reload
```

## Demo data

```bash
cd api
python scripts/generate_mocks.py
python scripts/validate_mocks.py
python scripts/reset_demo.py
```

## Tests

```bash
cd api
pytest -q
```
