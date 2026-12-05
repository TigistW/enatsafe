import json
from pathlib import Path

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.db import get_db
from app.schemas.chat import ChatRequest, ChatResponse, RecommendedService
from app.services.llm import generate_chat_reply, LLMUnavailable
from app.services.rag import retrieve
from app.services.service_match import recommend_services

router = APIRouter(prefix="/chat", tags=["chat"])

EMERGENCY_NUMBER = settings.emergency_number

DEFAULT_DANGER = {
    "en": ["help me now", "in danger", "he is hurting me", "she is hurting me", "being followed", "emergency", "violence now", "please send help", "rape", "raped", "hit me", "abuse"],
    "am": ["እርዱኝ", "አደጋ ላይ ነኝ", "እየጎዳኝ ነው", "አስቸኳይ", "ስጋት ላይ ነኝ", "እየተከተለኝ ነው", "አሁን ጥቃት", "ደፈረ"],
}

SERVICE_KEYWORDS = {
    "health": ["clinic", "hospital", "doctor", "medical", "injury", "health", "rape", "raped", "ክሊኒክ", "ሆስፒታል", "ህክምና", "ጉዳት"],
    "legal": ["legal", "lawyer", "rights", "police report", "court", "reporting", "ህግ", "መብት", "ጠበቃ", "ፖሊስ", "ሪፖርት"],
    "counselling": ["counselling", "counseling", "talk", "trauma", "support", "psychosocial", "therapy", "abuse", "unsafe", "ድጋፍ", "ምክር", "ስነ-ልቦና"],
    "shelter": ["shelter", "safe place", "housing", "sleep", "home", "unsafe at home", "መጠለያ", "ደህንነቱ የተጠበቀ ቦታ", "መኖሪያ"],
    "police": ["police", "officer", "emergency desk", "ፖሊስ"],
}


def _detect_language(text_value: str, hinted: str | None) -> str:
    if hinted in {"en", "am"}:
        return hinted
    for ch in text_value:
        if "\u1200" <= ch <= "\u137F":
            return "am"
    return "en"


def _suggest_services(message: str, retrieved: list[dict] | None = None, recommended: list[dict] | None = None) -> list[str]:
    m = message.lower()
    found: list[str] = []
    for svc, kws in SERVICE_KEYWORDS.items():
        if any(kw.lower() in m for kw in kws):
            found.append(svc)
    for r in (retrieved or []):
        st = (r.get("service_type") or "").strip()
        if st and st not in found:
            found.append(st)
    for r in (recommended or []):
        st = (r.get("type") or "").strip()
        if st and st not in found:
            found.append(st)
    order = ["health", "legal", "counselling", "shelter", "police"]
    return [s for s in order if s in found][:4]


def _load_danger_phrases() -> dict:
    candidates = [
        Path(__file__).resolve().parents[2] / "mock_data" / "danger_phrases.json",
        Path(__file__).resolve().parents[3] / "mock_data" / "danger_phrases.json",
    ]
    for p in candidates:
        if p.exists():
            try:
                return json.loads(p.read_text(encoding="utf-8"))
            except Exception:
                return DEFAULT_DANGER
    return DEFAULT_DANGER


def _services_context(recommended: list[dict]) -> list[dict]:
    chunks = []
    for s in recommended:
        dist = f", distance_km: {s['distance_km']}" if s.get("distance_km") is not None else ""
        content = (
            f"Recommended service (fictional demo, not verified): {s['name']}\n"
            f"Type: {s['type']}. Phone: {s.get('phone')}. Hours: {s.get('hours')}{dist}.\n"
            f"Location: lat {s.get('lat')}, lng {s.get('lng')}. Verified: no."
        )
        chunks.append({"kind": "service", "title": s["name"], "source": "services_db", "content": content, "service_type": s.get("type")})
    return chunks


def _fallback_answer(lang: str, top: list[dict], suggested: list[str], recommended: list[dict]) -> tuple[str, bool]:
    if recommended:
        if lang == "am":
            lines = ["ከአቅራቢያዎ በሚገኙ ምናባዊ (ያልተረጋገጡ) አገልግሎቶች ውስጥ እነዚህ ተመራጭ ሊሆኑ ይችላሉ። የህግ/የህክምና/የአደጋ ውሳኔ አልሰጥም።"]
        else:
            lines = ["Based on your location and what you asked for, these nearby fictional (not verified) services may be a good fit. I can't make legal, medical, or risk-assessment decisions."]
        for s in recommended[:3]:
            dist = f" ({s['distance_km']} km away)" if s.get('distance_km') is not None else ""
            lines.append(f"- {s['name']} [{s['type']}] — {s.get('phone')}, {s.get('hours')}{dist}")
        return "\n".join(lines), True

    if top:
        if lang == "am":
            lines = ["ከመመሪያው የተገኘ አጠቃላይ መረጃ (ምናባዊ፣ ያልተረጋገጠ)። የህግ/የህክምና/የአደጋ ውሳኔ አልሰጥም።"]
        else:
            lines = ["Here is some general guidance from the guide (fictional demo, not verified). I can't make legal, medical, or risk-assessment decisions."]
        for r in top[:2]:
            content = (r.get("content") or "").strip().replace("\n", " ")
            lines.append("- " + content[:260])
        return "\n".join(lines), True

    if lang == "am":
        answer = "እንዴት መርዳት እንደምችል ለመረዳት ትንሽ ተጨማሪ ይንገሩኝ። የጤና፣ የህግ፣ የምክር ወይም የመጠለያ አገልግሎት እየፈለጉ ነው? (የህግ/የህክምና/የአደጋ ውሳኔ አልሰጥም።)"
    else:
        answer = "I’m here to help. Could you tell me a bit more about what you need (healthcare, legal aid, counselling, or shelter)? I can’t make legal, medical, or risk-assessment decisions."
    if not suggested:
        suggested.extend(["health", "legal", "counselling", "shelter"])
    return answer, False


@router.post("", response_model=ChatResponse)
def chat(payload: ChatRequest, db: Session = Depends(get_db)):
    lang = _detect_language(payload.message, payload.language)
    danger_phrases = _load_danger_phrases()
    m = payload.message.lower()
    emergency = False
    for phrase in danger_phrases.get(lang, []) + danger_phrases.get("en", []):
        if phrase.lower() in m:
            emergency = True
            break
    emergency_contacts = [{"label": "Emergency", "number": EMERGENCY_NUMBER}]

    recommended = recommend_services(db, message=payload.message, lat=payload.lat, lng=payload.lng, limit=3, min_score=0.5)
    results = retrieve(db, payload.message, lang, top_k=4)
    suggested = _suggest_services(payload.message, results, recommended)

    min_score = 0.08
    top = [r for r in results if float(r.get("score", 0)) >= min_score]
    context = _services_context(recommended) + top

    answer = None
    from_kb = bool(top or recommended)
    llm_key = (settings.groq_api_key or "").strip()
    if llm_key:
        try:
            answer = generate_chat_reply(
                message=payload.message,
                history=[h.model_dump() for h in payload.history],
                context_chunks=context or results[:3],
                lang=lang,
                emergency=emergency,
                emergency_number=EMERGENCY_NUMBER,
                suggested_service_types=suggested,
            )
            from_kb = bool(top or recommended)
        except LLMUnavailable:
            answer = None

    if answer is None:
        answer, from_kb = _fallback_answer(lang, top, suggested, recommended)

    if not suggested and recommended:
        suggested = [recommended[0]["type"]]

    return ChatResponse(
        answer=answer,
        suggested_service_types=suggested,
        emergency=emergency,
        emergency_contacts=emergency_contacts if emergency else [],
        from_knowledge_base=from_kb,
        recommended_services=[RecommendedService(**s) for s in recommended],
        is_fictional=True,
    )
