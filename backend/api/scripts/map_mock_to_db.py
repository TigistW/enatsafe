"""
Map mock JSON data (services, providers, referrals) to the database.

Usage:
    # Use database from .env
    python scripts/map_mock_to_db.py

    # Map to a specific remote database URL
    python scripts/map_mock_to_db.py --db-url "postgresql+psycopg2://user:pass@host:5432/dbname"

    # Dry-run validation only (no DB modifications)
    python scripts/map_mock_to_db.py --dry-run

    # Reset/drop tables first and populate fresh
    python scripts/map_mock_to_db.py --drop-first

    # Skip pgvector knowledge ingestion
    python scripts/map_mock_to_db.py --skip-knowledge
"""

import argparse
import json
import os
import re
import sys
from pathlib import Path

# Add backend/api to sys.path
API_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(API_ROOT))

from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker, Session

from app.core.config import settings
from app.core.db import Base, SessionLocal, engine
from app.core.security import hash_password, hash_referral_code, encrypt_text
from app.models import Service, Provider, Referral
from app.services.rag import ingest_knowledge

MOCK_DIR = API_ROOT / "mock_data"


def mask_db_url(url: str) -> str:
    """Mask password in DB connection string for safe console logging."""
    return re.sub(r":([^:@/]+)@", r":****@", url)


def normalize_db_url(url: str) -> str:
    """Ensure driver prefix is postgresql+psycopg2."""
    if url.startswith("postgres://"):
        return "postgresql+psycopg2://" + url[len("postgres://"):]
    if url.startswith("postgresql://") and not url.startswith("postgresql+"):
        return "postgresql+psycopg2://" + url[len("postgresql://"):]
    return url


def load_json(path: Path):
    if not path.exists():
        return None
    return json.loads(path.read_text(encoding="utf-8"))


def drop_existing_tables(target_engine):
    """Drop existing tables for clean re-population."""
    is_sqlite = target_engine.dialect.name == "sqlite"
    cascade = "" if is_sqlite else " CASCADE"
    with target_engine.begin() as conn:
        if is_sqlite:
            conn.execute(text("PRAGMA foreign_keys = OFF;"))
        for tbl in ["knowledge_chunks", "alerts", "referrals", "providers", "services", "alembic_version"]:
            conn.execute(text(f"DROP TABLE IF EXISTS {tbl}{cascade}"))
        if is_sqlite:
            conn.execute(text("PRAGMA foreign_keys = ON;"))


def map_services(db: Session, services_data: list[dict], dry_run: bool = False, verbose: bool = False) -> tuple[dict[str, int], int, int]:
    """Map services JSON to services table."""
    external_to_id = {}
    inserted = 0
    updated = 0

    for s in services_data:
        ext_id = s.get("id")
        if not ext_id:
            continue

        existing = None if dry_run else db.query(Service).filter(Service.external_id == ext_id).first()
        languages = s.get("languages", [])
        if isinstance(languages, list):
            languages_str = ",".join(languages)
        else:
            languages_str = str(languages or "")

        if existing:
            existing.type = s.get("type", existing.type)
            existing.name_en = s.get("name_en", existing.name_en)
            existing.name_am = s.get("name_am", existing.name_am)
            existing.description = s.get("description", existing.description)
            existing.lat = s.get("lat", existing.lat)
            existing.lng = s.get("lng", existing.lng)
            existing.phone = s.get("phone", existing.phone)
            existing.hours = s.get("hours", existing.hours)
            existing.languages = languages_str
            existing.cost = s.get("cost", existing.cost)
            existing.verified = s.get("verified", False)
            existing.is_fictional = s.get("is_fictional", True)
            external_to_id[ext_id] = existing.id
            updated += 1
            if verbose:
                print(f"  [Service Update] {ext_id} ({s.get('name_en')})")
        else:
            obj = Service(
                external_id=ext_id,
                type=s.get("type", "health"),
                name_en=s.get("name_en", ""),
                name_am=s.get("name_am"),
                description=s.get("description"),
                lat=float(s.get("lat", 0.0)),
                lng=float(s.get("lng", 0.0)),
                phone=s.get("phone"),
                hours=s.get("hours"),
                languages=languages_str,
                cost=s.get("cost"),
                verified=s.get("verified", False),
                is_fictional=s.get("is_fictional", True),
            )
            if not dry_run:
                db.add(obj)
                db.flush()
                external_to_id[ext_id] = obj.id
            else:
                external_to_id[ext_id] = -1
            inserted += 1
            if verbose:
                print(f"  [Service Insert] {ext_id} ({s.get('name_en')})")

    return external_to_id, inserted, updated


def map_providers(
    db: Session,
    providers_data: list[dict],
    external_to_id: dict[str, int],
    dry_run: bool = False,
    verbose: bool = False,
) -> tuple[int, int, dict[str, int]]:
    """Map providers JSON to providers table."""
    inserted = 0
    updated = 0
    roles_count: dict[str, int] = {}

    for p in providers_data:
        username = p.get("username")
        raw_password = p.get("password")
        if not username or not raw_password:
            continue

        role = p.get("role", "provider")
        roles_count[role] = roles_count.get(role, 0) + 1

        service_ext_id = p.get("service_external_id")
        service_id = external_to_id.get(service_ext_id) if service_ext_id else None

        existing = None if dry_run else db.query(Provider).filter(Provider.username == username).first()

        if existing:
            existing.password_hash = hash_password(raw_password)
            existing.service_id = service_id
            existing.role = role
            existing.is_active = p.get("is_active", True)
            existing.is_demo = p.get("is_demo", True)
            updated += 1
            if verbose:
                print(f"  [Provider Update] {username} (role: {role}, service: {service_ext_id})")
        else:
            obj = Provider(
                username=username,
                password_hash=hash_password(raw_password),
                service_id=service_id,
                role=role,
                is_active=p.get("is_active", True),
                is_demo=p.get("is_demo", True),
            )
            if not dry_run:
                db.add(obj)
            inserted += 1
            if verbose:
                print(f"  [Provider Insert] {username} (role: {role}, service: {service_ext_id})")

    return inserted, updated, roles_count


def map_referrals(
    db: Session,
    referrals_data: list[dict],
    external_to_id: dict[str, int],
    dry_run: bool = False,
    verbose: bool = False,
) -> tuple[int, int]:
    """Map demo referrals to referrals table."""
    inserted = 0
    updated = 0

    for r in referrals_data:
        code = r.get("code")
        service_ext_id = r.get("service_external_id")
        if not code or not service_ext_id:
            continue

        service_id = external_to_id.get(service_ext_id)
        if not service_id and not dry_run:
            continue

        code_hash = hash_referral_code(code)
        existing = None if dry_run else db.query(Referral).filter(Referral.code_hash == code_hash).first()
        fields = r.get("consented_fields", {})
        enc_fields = encrypt_text(json.dumps(fields, ensure_ascii=False)) if fields else None

        if existing:
            existing.service_id = service_id or existing.service_id
            existing.status = r.get("status", existing.status)
            if enc_fields:
                existing.consented_fields_encrypted = enc_fields
            updated += 1
            if verbose:
                print(f"  [Referral Update] code={code} -> status={r.get('status')}")
        else:
            obj = Referral(
                code_hash=code_hash,
                service_id=service_id if service_id and service_id > 0 else 1,
                consented_fields_encrypted=enc_fields,
                status=r.get("status", "sent"),
                is_demo=True,
            )
            if not dry_run:
                db.add(obj)
            inserted += 1
            if verbose:
                print(f"  [Referral Insert] code={code} -> status={r.get('status')}")

    return inserted, updated


def run_mapping(
    db_url: str | None = None,
    drop_first: bool = False,
    dry_run: bool = False,
    skip_knowledge: bool = False,
    services_file: Path | None = None,
    providers_file: Path | None = None,
    demo_file: Path | None = None,
    verbose: bool = False,
):
    target_url = normalize_db_url(db_url or settings.database_url)
    print(f"\n========================================================")
    print(f" EnatSafe Mock Data -> DB Mapper")
    print(f" Target DB : {mask_db_url(target_url)}")
    print(f" Dry Run   : {dry_run}")
    print(f" Drop First: {drop_first}")
    print(f"========================================================\n")

    # Load data files
    services_path = services_file or (MOCK_DIR / "services.json")
    providers_path = providers_file or (MOCK_DIR / "providers.json")
    demo_path = demo_file or (MOCK_DIR / "demo.json")

    services_data = load_json(services_path) or []
    demo_data = load_json(demo_path) or {}

    # Prefer providers.json; fallback to demo.json["providers"]
    providers_data = load_json(providers_path)
    if not providers_data:
        providers_data = demo_data.get("providers", [])
        print(f"Note: providers.json not found, loaded {len(providers_data)} providers from demo.json")
    else:
        print(f"Loaded {len(providers_data)} providers from {providers_path.name}")

    referrals_data = demo_data.get("referrals", [])

    print(f"Loaded {len(services_data)} services from {services_path.name}")
    print(f"Loaded {len(referrals_data)} referrals from {demo_path.name}\n")

    # Setup DB session
    if db_url:
        connect_args = {"check_same_thread": False} if target_url.startswith("sqlite") else {}
        target_engine = create_engine(target_url, future=True, pool_pre_ping=True, connect_args=connect_args)
        TargetSession = sessionmaker(bind=target_engine, autoflush=False, autocommit=False, future=True)
    else:
        target_engine = engine
        TargetSession = SessionLocal

    if not dry_run:
        if drop_first:
            print("Dropping existing tables...")
            drop_existing_tables(target_engine)

        print("Ensuring tables exist (create_all)...")
        Base.metadata.create_all(bind=target_engine)

    db: Session = TargetSession()
    try:
        print("\n--- Mapping Services ---")
        ext_to_id, s_ins, s_upd = map_services(db, services_data, dry_run=dry_run, verbose=verbose)
        print(f"Services: {s_ins} inserted, {s_upd} updated.")

        print("\n--- Mapping Providers ---")
        p_ins, p_upd, roles_count = map_providers(db, providers_data, ext_to_id, dry_run=dry_run, verbose=verbose)
        roles_summary = ", ".join(f"{role}: {count}" for role, count in sorted(roles_count.items()))
        print(f"Providers: {p_ins} inserted, {p_upd} updated ({roles_summary}).")

        print("\n--- Mapping Referrals ---")
        r_ins, r_upd = map_referrals(db, referrals_data, ext_to_id, dry_run=dry_run, verbose=verbose)
        print(f"Referrals: {r_ins} inserted, {r_upd} updated.")

        if not dry_run:
            db.commit()
            print("\nDatabase transaction committed successfully.")

            # Knowledge base ingestion (pgvector)
            if not skip_knowledge:
                print("\n--- Ingesting Knowledge Base (pgvector / RAG) ---")
                try:
                    k_count = ingest_knowledge(db, langs=("en", "am"))
                    if k_count > 0:
                        print(f"Knowledge ingestion complete: {k_count} chunks embedded and stored.")
                    else:
                        print("Knowledge pgvector extension not present or bypassed; local keyword fallback active.")
                except Exception as ex:
                    db.rollback()
                    print(f"Knowledge ingestion skipped (pgvector not available on remote DB: {ex}).")
        else:
            print("\n[Dry Run Completed] No changes were written to the database.")

        print(f"\n========================================================")
        print(f" SUMMARY")
        print(f"  Services  : {s_ins + s_upd} total ({s_ins} new, {s_upd} updated)")
        print(f"  Providers : {p_ins + p_upd} total ({p_ins} new, {p_upd} updated)")
        print(f"  Referrals : {r_ins + r_upd} total ({r_ins} new, {r_upd} updated)")
        print(f"========================================================\n")

    except Exception:
        if not dry_run:
            db.rollback()
        raise
    finally:
        db.close()


def main():
    parser = argparse.ArgumentParser(description="Map mock JSON data to EnatSafe database")
    parser.add_argument("--db-url", type=str, default=None, help="Target database connection URL (defaults to DATABASE_URL)")
    parser.add_argument("--drop-first", action="store_true", help="Drop existing tables before mapping")
    parser.add_argument("--dry-run", action="store_true", help="Validate and simulate mapping without saving to DB")
    parser.add_argument("--skip-knowledge", action="store_true", help="Skip pgvector knowledge base ingestion")
    parser.add_argument("--services-file", type=Path, default=None, help="Custom services.json path")
    parser.add_argument("--providers-file", type=Path, default=None, help="Custom providers.json path")
    parser.add_argument("--demo-file", type=Path, default=None, help="Custom demo.json path")
    parser.add_argument("--verbose", "-v", action="store_true", help="Show verbose mapping logs per record")

    args = parser.parse_args()

    run_mapping(
        db_url=args.db_url,
        drop_first=args.drop_first,
        dry_run=args.dry_run,
        skip_knowledge=args.skip_knowledge,
        services_file=args.services_file,
        providers_file=args.providers_file,
        demo_file=args.demo_file,
        verbose=args.verbose,
    )


if __name__ == "__main__":
    main()
