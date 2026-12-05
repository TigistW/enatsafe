import logging

import httpx

from app.core.config import settings

logger = logging.getLogger(__name__)


class LLMUnavailable(Exception):
    pass


def _system_prompt(lang: str, emergency: bool) -> str:
    base = (
        "You are EnatSafe, a warm, calm, privacy-first support assistant. "
        "Be conversational and human: acknowledge the person's message, respond naturally, and ask a gentle follow-up question when helpful. "
        "Use ONLY the provided knowledge-base context for factual information (guides and fictional service directory entries). "
        "When recommending services, mention only services that appear in the provided context and include concrete details from context (name, type, area, phone/hours) when relevant. "
        "If the context does not contain the answer, be honest and guide the person to relevant support service categories or the directory; do not invent facts. "
        "Do NOT give legal, medical, or risk-assessment decisions. Do not tell the person what they must do; offer options and information. "
        "Keep responses concise but supportive. "
        "This is fictional demo content (not verified)."
    )
    if emergency:
        base += (
            " Immediate danger may be present: clearly prioritize safety, encourage contacting local emergency services now, "
            "and show the emergency number provided in context."
        )
    if lang == "am":
        base += " Reply in Amharic."
    else:
        base += " Reply in the same language as the user when clear; otherwise reply in English."
    return base


def _format_context(chunks: list[dict]) -> str:
    if not chunks:
        return "(no relevant knowledge-base context found)"
    parts = []
    for i, c in enumerate(chunks, start=1):
        title = c.get("title") or c.get("source") or f"Source {i}"
        source = c.get("source") or ""
        kind = c.get("kind") or "context"
        content = (c.get("content") or c.get("text") or "").strip()
        parts.append(f"[{kind.upper()} {i} | {title} | {source}]\n{content}")
    return "\n\n".join(parts)


def _extract_content(message: dict) -> str:
    content = message.get("content")
    if isinstance(content, str) and content.strip():
        return content.strip()
    # Some Groq models (e.g. gpt-oss) may return reasoning but empty content when
    # max_tokens is too small or response shape differs.
    if isinstance(content, list):
        parts = []
        for item in content:
            if isinstance(item, dict) and item.get("type") == "text":
                txt = (item.get("text") or "").strip()
                if txt:
                    parts.append(txt)
        if parts:
            return "\n".join(parts).strip()
    reasoning = message.get("reasoning")
    if isinstance(reasoning, str) and reasoning.strip():
        return reasoning.strip()
    return ""


def generate_chat_reply(
    *,
    message: str,
    history: list[dict],
    context_chunks: list[dict],
    lang: str,
    emergency: bool,
    emergency_number: str,
    suggested_service_types: list[str] | None = None,
) -> str:
    api_key = (settings.groq_api_key or "").strip()
    if not api_key:
        raise LLMUnavailable("GROQ_API_KEY not configured")

    max_history = max(0, int(settings.chat_max_history_messages))
    trimmed = []
    for item in history[-max_history:]:
        role = item.get("role")
        content = (item.get("content") or "").strip()
        if role in {"user", "assistant"} and content:
            trimmed.append({"role": role, "content": content[:2000]})

    context_text = _format_context(context_chunks)
    suggestions = ", ".join(suggested_service_types or []) or "none"
    user_content = (
        f"Emergency number: {emergency_number}\n"
        f"Emergency detected: {'yes' if emergency else 'no'}\n"
        f"Suggested service categories: {suggestions}\n\n"
        f"Knowledge-base context (use this for factual/service details):\n{context_text}\n\n"
        f"User message:\n{message.strip()}"
    )

    payload = {
        "model": settings.groq_model,
        "messages": [
            {"role": "system", "content": _system_prompt(lang, emergency)},
            *trimmed,
            {"role": "user", "content": user_content},
        ],
        "temperature": 0.4,
        "max_tokens": 700,
    }
    headers = {"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"}
    url = settings.groq_base_url.rstrip("/") + "/chat/completions"

    try:
        with httpx.Client(timeout=settings.groq_timeout_seconds) as client:
            resp = client.post(url, json=payload, headers=headers)
        if resp.status_code >= 400:
            # Log status only (no prompt/response content)
            detail = ""
            try:
                err = resp.json().get("error", {})
                detail = err.get("code") or err.get("type") or ""
            except Exception:
                detail = ""
            logger.warning("Groq chat request failed status=%s detail=%s model=%s", resp.status_code, detail, settings.groq_model)
            raise LLMUnavailable(f"Groq error {resp.status_code}")
        data = resp.json()
        choices = data.get("choices") or []
        if not choices:
            raise LLMUnavailable("No choices")
        message_obj = (choices[0] or {}).get("message") or {}
        content = _extract_content(message_obj)
        if not content:
            logger.warning("Groq chat response had no usable content model=%s", settings.groq_model)
            raise LLMUnavailable("Empty response")
        return content
    except LLMUnavailable:
        raise
    except Exception as e:
        logger.warning("Groq chat request failed: %s", type(e).__name__)
        raise LLMUnavailable("Groq request failed") from e
