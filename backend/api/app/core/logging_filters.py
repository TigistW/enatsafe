import logging

SENSITIVE_PATHS = ("/chat", "/transcribe", "/referrals", "/alerts")


class SuppressSensitiveAccessFilter(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:
        try:
            msg = record.getMessage()
        except Exception:
            return True
        # uvicorn access log includes the path in the message; suppress sensitive endpoints
        for p in SENSITIVE_PATHS:
            if f" {p} " in msg or f'"{p}' in msg or f"{p}?" in msg:
                return False
        return True


def install_access_log_filters() -> None:
    logger = logging.getLogger("uvicorn.access")
    logger.addFilter(SuppressSensitiveAccessFilter())
