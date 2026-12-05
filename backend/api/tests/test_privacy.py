import io
import logging


def test_referral_status_has_no_consented_fields(client):
    r = client.post('/referrals', json={'service_id': 1, 'consented_fields': {'nickname': 'SecretNick'}})
    code = r.json()['reference_code']
    status = client.get(f'/referrals/{code}/status').json()
    assert status == {'status': 'sent', 'is_fictional': True}
    assert 'SecretNick' not in str(status)


def test_sensitive_access_logs_suppressed():
    # unit-style check on filter
    from app.core.logging_filters import SuppressSensitiveAccessFilter
    f = SuppressSensitiveAccessFilter()
    record = logging.LogRecord('uvicorn.access', logging.INFO, '', 0, '127.0.0.1:1 - "POST /chat HTTP/1.1" 200', None, None)
    assert f.filter(record) is False
    record2 = logging.LogRecord('uvicorn.access', logging.INFO, '', 0, '127.0.0.1:1 - "GET /health HTTP/1.1" 200', None, None)
    assert f.filter(record2) is True
