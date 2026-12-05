import os
import tempfile
from pathlib import Path

import httpx
from fastapi import HTTPException, UploadFile

from app.core.config import settings


async def _read_upload(audio: UploadFile) -> tuple[bytes, str, str]:
    content = await audio.read()
    if len(content) > 10 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="Audio too large")
    filename = audio.filename or "audio.wav"
    suffix = Path(filename).suffix or ".wav"
    content_type = audio.content_type or "application/octet-stream"
    return content, filename if Path(filename).suffix else f"audio{suffix}", content_type


def _demo_text(language: str | None) -> str:
    return "ቤት ውስጥ ደህንነት አይሰማኝም..." if language == "am" else "I am feeling unsafe at home and need support."


async def transcribe_audio_upload(audio: UploadFile | None, language: str | None) -> dict:
    # No audio bytes: safe demo fallback.
    if audio is None:
        return {"text": _demo_text(language), "language": language, "is_fictional": True}

    content, filename, content_type = await _read_upload(audio)
    if not content:
        return {"text": _demo_text(language), "language": language, "is_fictional": True}

    api_key = (settings.groq_api_key or "").strip()
    if api_key:
        url = settings.groq_base_url.rstrip("/") + "/audio/transcriptions"
        data = {"model": settings.groq_whisper_model}
        if language:
            data["language"] = language
        # prompt is optional; keep minimal and non-sensitive
        try:
            with httpx.Client(timeout=max(settings.groq_timeout_seconds, 30)) as client:
                resp = client.post(
                    url,
                    headers={"Authorization": f"Bearer {api_key}"},
                    data=data,
                    files={"file": (filename, content, content_type)},
                )
            if resp.status_code < 400:
                body = resp.json()
                text = (body.get("text") or "").strip()
                return {"text": text, "language": language or body.get("language"), "is_fictional": True}
            # fall through to local/demo on API failure
        except Exception:
            pass

    # Local whisper fallback (optional)
    tmp_path = None
    try:
        suffix = Path(filename).suffix or ".wav"
        with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as tmp:
            tmp_path = tmp.name
            tmp.write(content)

        try:
            from faster_whisper import WhisperModel  # type: ignore

            model_size = os.environ.get("WHISPER_MODEL", "small")
            model = WhisperModel(model_size, device="cpu", compute_type="int8")
            segments, info = model.transcribe(tmp_path, language=language)
            text = "".join(seg.text for seg in segments).strip()
            detected_lang = language or getattr(info, "language", None)
            return {"text": text, "language": detected_lang, "is_fictional": True}
        except Exception:
            try:
                import whisper  # type: ignore

                model = whisper.load_model(os.environ.get("WHISPER_MODEL", "small"))
                result = model.transcribe(tmp_path, language=language)
                return {"text": (result.get("text") or "").strip(), "language": language or result.get("language"), "is_fictional": True}
            except Exception:
                # No STT engine available: return safe demo text so the app remains usable.
                return {"text": _demo_text(language), "language": language, "is_fictional": True}
    finally:
        if tmp_path and os.path.exists(tmp_path):
            try:
                os.remove(tmp_path)
            except Exception:
                pass
