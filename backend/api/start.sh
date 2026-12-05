#!/usr/bin/env sh
set -e

export PYTHONPATH=.

alembic upgrade head
python scripts/seed.py

exec uvicorn app.main:app --host 0.0.0.0 --port "${PORT:-8000}"
