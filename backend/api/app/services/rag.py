import json
import math
import re
from pathlib import Path
from typing import Iterable

from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import settings

# Lightweight local "embedding" (hashing) so the system works offline with no external API.
# If pgvector extension/table exists, we store and query vectors; otherwise keyword fallback is used.

EMBED_DIM = 256


def _tokenize(s: str) -> list[str]:
    return [t.lower() for t in re.findall(r"[\w\u1200-\u137F]+", s) if len(t) > 1]


def embed_text(text_value: str) -> list[float]:
    vec = [0.0] * EMBED_DIM
    toks = _tokenize(text_value)
    if not toks:
        return vec
    for t in toks:
        h = hash(t) % EMBED_DIM
        vec[h] += 1.0
    norm = math.sqrt(sum(v * v for v in vec)) or 1.0
    return [v / norm for v in vec]


def _cosine(a: list[float], b: list[float]) -> float:
    return sum(x * y for x, y in zip(a, b))


def _knowledge_base_dir(lang: str) -> Path:
    candidates = [
        Path(settings.knowledge_dir) / lang,
        Path(__file__).resolve().parents[2] / "knowledge" / lang,  # /app/knowledge (container copy)
        Path(__file__).resolve().parents[3] / "knowledge" / lang,  # backend/knowledge (local repo)
    ]
    for p in candidates:
        if p.exists():
            return p
    return candidates[-1]


def _mock_data_dir() -> Path:
    # backend/api/app/services/rag.py -> parents[2] == backend/api
    p = Path(__file__).resolve().parents[2] / "mock_data"
    if p.exists():
        return p
    return Path(__file__).resolve().parents[3] / "api" / "mock_data"


def _strip_frontmatter(raw: str) -> tuple[dict[str, str], str]:
    meta: dict[str, str] = {}
    text_body = raw
    if raw.startswith("---"):
        parts = raw.split("---", 2)
        if len(parts) >= 3:
            fm = parts[1].strip().splitlines()
            for line in fm:
                if ":" in line:
                    k, v = line.split(":", 1)
                    meta[k.strip()] = v.strip()
            text_body = parts[2].lstrip("\n")
    return meta, text_body


def _is_content_chunk(text_value: str) -> bool:
    t = text_value.strip()
    if not t or len(t) < 40:
        return False
    if t.startswith("---"):
        return False
    lower = t.lower()
    if lower.startswith("id:") and "source:" in lower and "verified:" in lower:
        return False
    lines = [ln for ln in t.splitlines() if ln.strip()]
    if len(lines) <= 1 and len(t) < 120:
        return False
    return True


def _service_city_hint(s: dict) -> str:
    name = f"{s.get('name_en','')} {s.get('name_am','')}".lower()
    if "bahir dar" in name or "ባህር" in name:
        return "Bahir Dar"
    if "adama" in name or "አዳማ" in name:
        return "Adama"
    return "Addis Ababa"


def load_service_chunks(lang: str) -> list[dict]:
    path = _mock_data_dir() / "services.json"
    if not path.exists():
        return []
    try:
        services = json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return []
    chunks: list[dict] = []
    for s in services:
        city = _service_city_hint(s)
        svc_type = str(s.get("type", "service"))
        name_en = str(s.get("name_en", ""))
        name_am = str(s.get("name_am", ""))
        name = name_am if lang == "am" and name_am else name_en
        alt_name = name_en if lang == "am" else name_am
        languages = s.get("languages") or []
        if isinstance(languages, list):
            languages_str = ", ".join(str(x) for x in languages)
        else:
            languages_str = str(languages)
        phone = str(s.get("phone", ""))
        hours = str(s.get("hours", ""))
        cost = str(s.get("cost", ""))
        verified = bool(s.get("verified", False))
        fictional = bool(s.get("is_fictional", True))
        lat = s.get("lat")
        lng = s.get("lng")
        type_label = {
            "health": "Healthcare / clinic",
            "legal": "Legal aid",
            "counselling": "Counselling / psychosocial support",
            "shelter": "Shelter / safe housing",
            "police": "Police (fictional demo desk)",
        }.get(svc_type, svc_type)

        if lang == "am":
            text_value = (
                f"አገልግሎት (ምናባዊ የሙከራ መረጃ፣ ያልተረጋገጠ): {name}.\n"
                f"አይነት: {type_label} ({svc_type}).\n"
                f"ከተማ/አካባቢ: {city}.\n"
                f"ስልክ: {phone}.\n"
                f"ሰዓታት: {hours}.\n"
                f"ቋንቋዎች: {languages_str}.\n"
                f"ዋጋ: {cost}.\n"
                f"የተረጋገጠ: {'አዎ' if verified else 'አይ'} | ምናባዊ: {'አዎ' if fictional else 'አይ'}.\n"
                f"መግለጫ: ይህ ለድጋፍ ሊያገናኝ የሚችል የ{type_label} አገልግሎት ነው። ከመጠቀምዎ በፊት ዝርዝሩን ያረጋግጡ።"
            )
        else:
            text_value = (
                f"Service (fictional demo data, not verified): {name_en}.\n"
                f"Type: {type_label} ({svc_type}).\n"
                f"Area: {city}.\n"
                f"Phone: {phone}.\n"
                f"Hours: {hours}.\n"
                f"Languages: {languages_str}.\n"
                f"Cost: {cost}.\n"
                f"Verified: {'yes' if verified else 'no'} | Fictional: {'yes' if fictional else 'no'}.\n"
                f"Description: This is a {type_label.lower()} option a person can contact for support. Confirm details before use."
            )
        # add keywords to help lexical retrieval
        keywords = f" keywords: {svc_type} {type_label} {city} {name_en} {name_am} {phone} support help"
        chunks.append({
            "doc_id": str(s.get("id")),
            "chunk_id": f"service:{s.get('id')}:{lang}",
            "title": name,
            "topic_title": name,
            "text": text_value + "\n" + keywords,
            "source": "services.json",
            "language": lang,
            "kind": "service",
            "service_type": svc_type,
            "city": city,
            "phone": phone,
        })
    return chunks


def load_chunks(lang: str) -> list[dict]:
    base = _knowledge_base_dir(lang)
    chunks: list[dict] = []
    if base.exists():
        for p in sorted(base.glob("*.md")):
            raw = p.read_text(encoding="utf-8", errors="ignore")
            meta, body = _strip_frontmatter(raw)
            title = meta.get("title") or p.stem
            parts: list[tuple[str, str]] = []
            current: list[str] = []
            section_title = title
            for line in body.splitlines():
                if line.startswith("#"):
                    if current:
                        parts.append((section_title, "\n".join(current).strip()))
                        current = []
                    section_title = line.lstrip("# ").strip() or section_title
                current.append(line)
            if current:
                parts.append((section_title, "\n".join(current).strip()))

            idx = 0
            for section_title, part in parts:
                if not _is_content_chunk(part):
                    continue
                idx += 1
                chunks.append(
                    {
                        "doc_id": p.stem,
                        "chunk_id": f"{p.stem}:{idx}",
                        "title": section_title or title,
                        "topic_title": title,
                        "text": part,
                        "source": p.name,
                        "language": lang,
                        "kind": "guide",
                    }
                )

    # Add fictional service directory as factual RAG source
    chunks.extend(load_service_chunks(lang))
    return chunks


def ensure_pgvector(db: Session) -> bool:
    try:
        db.execute(text("CREATE EXTENSION IF NOT EXISTS vector"))
        db.execute(text(
            """
            CREATE TABLE IF NOT EXISTS knowledge_chunks (
                id SERIAL PRIMARY KEY,
                doc_id TEXT NOT NULL,
                chunk_id TEXT NOT NULL UNIQUE,
                language TEXT NOT NULL,
                title TEXT NOT NULL,
                source TEXT NOT NULL,
                content TEXT NOT NULL,
                embedding vector(256)
            )
            """
        ))
        db.commit()
        return True
    except Exception:
        db.rollback()
        return False


def ingest_knowledge(db: Session, langs: Iterable[str] = ("en", "am")) -> int:
    if not ensure_pgvector(db):
        return 0
    count = 0
    for lang in langs:
        # replace stale chunks for this language (removes old frontmatter chunks)
        db.execute(text("DELETE FROM knowledge_chunks WHERE language = :lang"), {"lang": lang})
        for c in load_chunks(lang):
            emb = embed_text(c["text"])
            vec_literal = "[" + ",".join(f"{x:.6f}" for x in emb) + "]"
            db.execute(text(
                """
                INSERT INTO knowledge_chunks (doc_id, chunk_id, language, title, source, content, embedding)
                VALUES (:doc_id, :chunk_id, :language, :title, :source, :content, CAST(:embedding AS vector))
                ON CONFLICT (chunk_id) DO UPDATE SET content=EXCLUDED.content, embedding=EXCLUDED.embedding, title=EXCLUDED.title
                """
            ), {**c, "embedding": vec_literal})
            count += 1
    db.commit()
    return count


def _score_chunk(query: str, c: dict) -> float:
    q = embed_text(query)
    q_tokens = set(_tokenize(query))
    text_value = c.get("content") or c.get("text") or ""
    emb_score = _cosine(q, embed_text(text_value))
    hay_tokens = set(_tokenize(text_value))
    overlap = len(q_tokens & hay_tokens)

    title = ((c.get("title") or "") + " " + (c.get("source") or "") + " " + (c.get("doc_id") or "")).lower()
    title_boost = 0.0
    for t in q_tokens:
        if t in title:
            title_boost += 0.08

    # service-aware boosts for common intents
    service_type = str(c.get("service_type") or "").lower()
    hay = text_value.lower()
    boost = 0.0
    if service_type:
        boost += 0.03
        if service_type in {"counselling"} and ("counsel" in " ".join(q_tokens) or "therapy" in " ".join(q_tokens) or "psychosocial" in hay):
            boost += 0.25
        if service_type == "health" and any(t in q_tokens for t in ["clinic", "hospital", "doctor", "medical", "health", "injury"]):
            boost += 0.25
        if service_type == "legal" and any(t in q_tokens for t in ["legal", "lawyer", "rights", "report", "police", "court"]):
            boost += 0.2
        if service_type == "shelter" and any(t in q_tokens for t in ["shelter", "housing", "safe", "place", "sleep"]):
            boost += 0.25
    # generic location/help intents
    if any(t in q_tokens for t in ["addis", "ababa", "bahir", "dar", "adama"]) and any(t in hay for t in ["addis", "bahir", "adama"]):
        boost += 0.15

    return emb_score + (0.05 * overlap) + title_boost + boost


def retrieve(db: Session | None, query: str, lang: str, top_k: int = 3) -> list[dict]:
    # Try pgvector first
    if db is not None:
        try:
            q_emb = embed_text(query)
            vec_literal = "[" + ",".join(f"{x:.6f}" for x in q_emb) + "]"
            rows = db.execute(text(
                """
                SELECT chunk_id, title, source, content, 1 - (embedding <=> CAST(:embedding AS vector)) AS score
                FROM knowledge_chunks
                WHERE language = :lang
                ORDER BY embedding <=> CAST(:embedding AS vector)
                LIMIT :k
                """
            ), {"embedding": vec_literal, "lang": lang, "k": max(top_k, 8)}).mappings().all()
            if rows:
                candidates = [dict(r) for r in rows if _is_content_chunk(dict(r).get("content") or "")]
                # re-rank with lexical/title boost for better topic match
                for r in candidates:
                    r["score"] = _score_chunk(query, r)
                candidates.sort(key=lambda x: float(x.get("score", 0)), reverse=True)
                if candidates:
                    return candidates[:top_k]
                # fall through to local if DB rows were unusable (e.g. stale frontmatter)
        except Exception:
            try:
                db.rollback()
            except Exception:
                pass

    # Fallback: keyword scoring over local markdown + service mock data
    chunks = load_chunks(lang)
    scored = []
    for c in chunks:
        scored.append((_score_chunk(query, c), c))
    scored.sort(key=lambda x: x[0], reverse=True)
    out = []
    for score, c in scored[:top_k]:
        if score <= 0:
            continue
        out.append({
            "chunk_id": c["chunk_id"],
            "title": c["title"],
            "source": c["source"],
            "content": c["text"],
            "score": score,
            "service_type": c.get("service_type"),
            "kind": c.get("kind"),
        })
    return out
