from fastapi import APIRouter, File, UploadFile, Request
from pydantic import BaseModel

from app.services.transcription import transcribe_audio_upload

router = APIRouter(prefix="/transcribe", tags=["transcribe"])


class TranscribeOut(BaseModel):
    text: str
    language: str | None = None
    is_fictional: bool = True


@router.post("", response_model=TranscribeOut)
async def transcribe_audio(
    request: Request,
    audio: UploadFile | None = File(default=None),
    language: str | None = None,  # "am" or "en" hint
):
    # Privacy: do not log content. Audio is processed then discarded.
    # Accept multipart audio (real) or JSON {"language","sample":true} (demo fallback).
    if audio is None:
        ctype = (request.headers.get("content-type") or "").lower()
        if "application/json" in ctype:
            try:
                body = await request.json()
            except Exception:
                body = {}
            if isinstance(body, dict):
                language = language or body.get("language")
                # explicit text is only for controlled demo/testing payloads
                sample = (body.get("text") or body.get("sample_text") or "").strip()
                if sample:
                    return TranscribeOut(text=sample, language=language, is_fictional=True)
    result = await transcribe_audio_upload(audio, language)
    return TranscribeOut(**result)
