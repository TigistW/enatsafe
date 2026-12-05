import os
import subprocess
import sys
from pathlib import Path

from sqlalchemy import text

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from app.core.db import engine, Base
from app import models  # noqa

ROOT = Path(__file__).resolve().parents[1]


def main():
    # Re-generate and validate mocks first
    subprocess.check_call([sys.executable, str(ROOT / "scripts" / "generate_mocks.py")])
    subprocess.check_call([sys.executable, str(ROOT / "scripts" / "validate_mocks.py")])

    # Wipe tables (works for sqlite/postgres)
    with engine.begin() as conn:
        conn.execute(text("DROP TABLE IF EXISTS alerts CASCADE"))
        conn.execute(text("DROP TABLE IF EXISTS referrals CASCADE"))
        conn.execute(text("DROP TABLE IF EXISTS providers CASCADE"))
        conn.execute(text("DROP TABLE IF EXISTS services CASCADE"))
        # alembic version table may exist
        conn.execute(text("DROP TABLE IF EXISTS alembic_version CASCADE"))

    # Recreate via migrations if alembic available, else create_all
    env = os.environ.copy()
    try:
        subprocess.check_call(["alembic", "upgrade", "head"], cwd=str(ROOT), env=env)
    except Exception:
        Base.metadata.create_all(bind=engine)

    subprocess.check_call([sys.executable, str(ROOT / "scripts" / "seed.py")], env=env)
    print("Demo reset complete.")


if __name__ == "__main__":
    main()
