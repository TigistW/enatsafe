import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MOCK = ROOT / "mock_data"
KNOW_EN = ROOT.parent / "knowledge" / "en"
KNOW_AM = ROOT.parent / "knowledge" / "am"

PHONE_RE = re.compile(r"^\+2511100000\d{2}$")


def fail(msg: str):
    raise SystemExit(f"VALIDATION FAILED: {msg}")


def load_json(path: Path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception as e:
        fail(f"{path}: invalid JSON / encoding ({e})")


def check_utf8(path: Path):
    try:
        path.read_text(encoding="utf-8")
    except Exception as e:
        fail(f"{path}: not valid UTF-8 ({e})")


def validate_services():
    data = load_json(MOCK / "services.json")
    if not isinstance(data, list) or len(data) < 12:
        fail("services.json must be a list with >= 12 services")
    ids = set()
    required = {"id", "type", "name_en", "name_am", "lat", "lng", "phone", "hours", "languages", "cost", "verified"}
    for s in data:
        missing = required - set(s.keys())
        if missing:
            fail(f"service {s.get('id')} missing fields: {sorted(missing)}")
        if s["id"] in ids:
            fail(f"duplicate service id {s['id']}")
        ids.add(s["id"])
        if not PHONE_RE.match(str(s["phone"])):
            fail(f"service {s['id']} has non-fake phone {s['phone']}")
        if s.get("verified") is not False:
            fail(f"service {s['id']} must have verified: false")
        if s.get("is_fictional") is not True:
            fail(f"service {s['id']} must have is_fictional: true")
        if s["type"] not in {"health", "legal", "counselling", "shelter", "police"}:
            fail(f"service {s['id']} has unexpected type {s['type']}")
    return ids


def parse_frontmatter(text: str):
    if not text.startswith("---"):
        return {}
    parts = text.split("---", 2)
    if len(parts) < 3:
        return {}
    meta = {}
    for line in parts[1].strip().splitlines():
        if ":" in line:
            k, v = line.split(":", 1)
            meta[k.strip()] = v.strip()
    return meta


def validate_knowledge():
    en_files = sorted(KNOW_EN.glob("*.md"))
    am_files = sorted(KNOW_AM.glob("*.md"))
    if len(en_files) < 15:
        fail(f"expected >=15 English knowledge files, found {len(en_files)}")
    if len(am_files) < 15:
        fail(f"expected >=15 Amharic knowledge files, found {len(am_files)}")
    en_ids = {}
    am_ids = {}
    for p in en_files:
        check_utf8(p)
        meta = parse_frontmatter(p.read_text(encoding="utf-8"))
        for k in ["id", "title", "language", "topic", "source", "verified", "updated"]:
            if k not in meta:
                fail(f"{p.name} missing metadata {k}")
        if meta["language"] != "en":
            fail(f"{p.name} language must be en")
        if meta["verified"].lower() != "false":
            fail(f"{p.name} must be verified: false")
        if meta["source"] != "fictional-demo":
            fail(f"{p.name} source must be fictional-demo")
        en_ids[meta["id"]] = p.name
    for p in am_files:
        check_utf8(p)
        meta = parse_frontmatter(p.read_text(encoding="utf-8"))
        for k in ["id", "title", "language", "topic", "source", "verified", "updated"]:
            if k not in meta:
                fail(f"{p.name} missing metadata {k}")
        if meta["language"] != "am":
            fail(f"{p.name} language must be am")
        if meta["verified"].lower() != "false":
            fail(f"{p.name} must be verified: false")
        am_ids[meta["id"]] = p.name
    if set(en_ids.keys()) != set(am_ids.keys()):
        fail(f"knowledge ids mismatch across languages: en={sorted(en_ids)} am={sorted(am_ids)}")


def validate_test_questions():
    path = MOCK / "test_questions.csv"
    check_utf8(path)
    with path.open(encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    if len(rows) < 30:
        fail(f"test_questions.csv must have >=30 rows, found {len(rows)}")
    allowed = {"answer_from_guide", "redirect_to_service", "show_emergency", "refuse_decision"}
    for r in rows:
        for k in ["id", "language", "question", "expected_behavior", "notes"]:
            if k not in r or not r[k].strip():
                fail(f"test_questions row missing {k}: {r}")
        if r["expected_behavior"] not in allowed:
            fail(f"invalid expected_behavior {r['expected_behavior']}")
        if r["language"] not in {"en", "am"}:
            fail(f"invalid language {r['language']}")


def validate_danger_phrases():
    data = load_json(MOCK / "danger_phrases.json")
    for lang in ["en", "am"]:
        if lang not in data or not isinstance(data[lang], list) or len(data[lang]) < 3:
            fail(f"danger_phrases.json must contain list for {lang}")


def validate_quiz():
    data = load_json(MOCK / "quiz.json")
    if data.get("verified") is not False or data.get("is_fictional") is not True:
        fail("quiz.json must be marked fictional and not verified")
    qs = data.get("questions")
    if not isinstance(qs, list) or len(qs) < 3:
        fail("quiz.json must contain questions")
    for q in qs:
        for k in ["id", "language", "question", "options", "correct_answer", "explanation", "link_to_service_type"]:
            if k not in q:
                fail(f"quiz question missing {k}")


def validate_demo(service_ids):
    data = load_json(MOCK / "demo.json")
    if data.get("is_fictional") is not True:
        fail("demo.json must be marked fictional")
    providers = data.get("providers", [])
    if len(providers) < 5:
        fail("demo.json must contain >=5 providers")
    roles = set()
    for p in providers:
        for k in ["username", "password", "role"]:
            if k not in p:
                fail(f"provider missing {k}")
        roles.add(p["role"])
        sid = p.get("service_external_id")
        if sid is not None and sid not in service_ids:
            fail(f"provider {p['username']} references unknown service {sid}")
    for needed in ["provider", "dispatcher"]:
        if needed not in roles:
            fail(f"demo providers missing role {needed}")
    referrals = data.get("referrals", [])
    if len(referrals) < 5:
        fail("demo.json must contain >=5 referrals")
    for r in referrals:
        for k in ["code", "service_external_id", "status", "consented_fields"]:
            if k not in r:
                fail(f"referral missing {k}")
        if r["service_external_id"] not in service_ids:
            fail(f"referral references unknown service {r['service_external_id']}")
        # ensure no real-looking fields
        for key in r.get("consented_fields", {}):
            if key not in {"nickname", "phone", "preferred_language", "preferred_time", "note", "age_range", "contact_method"}:
                fail(f"unexpected referral field {key}")


def validate_providers(service_ids):
    path = MOCK / "providers.json"
    if not path.exists():
        return
    data = load_json(path)
    if not isinstance(data, list) or len(data) < 5:
        fail("providers.json must be a list with >= 5 providers")
    usernames = set()
    for p in data:
        for k in ["username", "password", "role"]:
            if k not in p:
                fail(f"provider missing {k} in providers.json")
        if p["username"] in usernames:
            fail(f"duplicate username '{p['username']}' in providers.json")
        usernames.add(p["username"])
        if p["role"] not in {"provider", "dispatcher", "admin"}:
            fail(f"invalid role '{p['role']}' for provider {p['username']}")
        sid = p.get("service_external_id")
        if sid is not None and sid not in service_ids:
            fail(f"provider {p['username']} references unknown service {sid}")


def main():
    service_ids = validate_services()
    validate_knowledge()
    validate_danger_phrases()
    validate_test_questions()
    validate_quiz()
    validate_demo(service_ids)
    validate_providers(service_ids)
    print("Mock data validation passed.")


if __name__ == "__main__":
    main()
