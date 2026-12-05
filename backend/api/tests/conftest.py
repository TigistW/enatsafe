import os
import sys
import importlib
from pathlib import Path
import pytest
from fastapi.testclient import TestClient


def _purge_app_modules():
    for m in list(sys.modules):
        if m == "app" or m.startswith("app."):
            # keep package root? easier purge all app modules
            del sys.modules[m]


@pytest.fixture()
def client(tmp_path, monkeypatch):
    db_path = tmp_path / "test.db"
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_path}")
    monkeypatch.setenv("SECRET_KEY", "test-secret-key-for-tests-1234567890")
    monkeypatch.setenv("FIELD_ENCRYPTION_KEY", "test-field-key")
    monkeypatch.setenv("RATE_LIMIT_PER_MINUTE", "1000")
    monkeypatch.setenv("KNOWLEDGE_DIR", str(Path(__file__).resolve().parents[2] / "knowledge"))

    _purge_app_modules()

    from app.core import config as config_mod
    importlib.reload(config_mod)
    from app.core import db as db_mod
    importlib.reload(db_mod)
    from app.core import security as sec_mod
    importlib.reload(sec_mod)

    # import models fresh
    import app.models  # noqa: F401
    db_mod.Base.metadata.create_all(bind=db_mod.engine)

    from app.models.service import Service
    from app.models.provider import Provider
    db = db_mod.SessionLocal()
    svc = Service(external_id="svc-health-01", type="health", name_en="Test Health", name_am="Test", lat=9.0, lng=38.7, phone="+251110000001", hours="24/7", languages="en,am", cost="free", verified=False, is_fictional=True)
    db.add(svc)
    db.flush()
    db.add(Provider(username="provider_health", password_hash=sec_mod.hash_password("demo-health-123"), service_id=svc.id, role="provider", is_active=True, is_demo=True))
    db.add(Provider(username="dispatcher_demo", password_hash=sec_mod.hash_password("demo-dispatch-123"), service_id=None, role="dispatcher", is_active=True, is_demo=True))
    db.commit()
    db.close()

    from app.main import app
    with TestClient(app) as c:
        yield c

    db_mod.Base.metadata.drop_all(bind=db_mod.engine)
    db_mod.engine.dispose()
    _purge_app_modules()
