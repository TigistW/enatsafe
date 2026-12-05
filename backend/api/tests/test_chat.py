
def test_chat_returns_from_knowledge_or_fallback(client):
    r = client.post('/chat', json={'message': 'What are my basic rights?', 'language': 'en'})
    assert r.status_code == 200
    data = r.json()
    assert data['is_fictional'] is True
    assert 'suggested_service_types' in data
    assert isinstance(data['from_knowledge_base'], bool)


def test_chat_danger_flag(client):
    r = client.post('/chat', json={'message': 'help me now I am in danger', 'language': 'en'})
    assert r.status_code == 200
    data = r.json()
    assert data['emergency'] is True
    assert len(data['emergency_contacts']) >= 1


def test_chat_accepts_history_and_uses_llm_when_configured(client, monkeypatch):
    from app.core import config as config_mod
    monkeypatch.setattr(config_mod.settings, 'groq_api_key', 'test-key')

    captured = {}

    def fake_generate_chat_reply(**kwargs):
        captured.update(kwargs)
        return 'Grounded conversational answer.'

    import app.routers.chat as chat_mod
    monkeypatch.setattr(chat_mod, 'generate_chat_reply', fake_generate_chat_reply)

    r = client.post('/chat', json={
        'message': 'Can you explain that more?',
        'language': 'en',
        'history': [
            {'role': 'user', 'content': 'What are my basic rights?'},
            {'role': 'assistant', 'content': 'You can choose what to share.'}
        ]
    })
    assert r.status_code == 200
    data = r.json()
    assert data['answer'] == 'Grounded conversational answer.'
    assert data['from_knowledge_base'] is True
    assert captured['history'][0]['role'] == 'user'
    assert len(captured['context_chunks']) >= 1


def test_chat_falls_back_when_llm_fails(client, monkeypatch):
    from app.core import config as config_mod
    monkeypatch.setattr(config_mod.settings, 'groq_api_key', 'test-key')

    def fake_generate_chat_reply(**kwargs):
        raise RuntimeError('boom')

    import app.routers.chat as chat_mod
    import app.services.llm as llm_mod
    monkeypatch.setattr(chat_mod, 'generate_chat_reply', lambda **kwargs: (_ for _ in ()).throw(llm_mod.LLMUnavailable('boom')))

    r = client.post('/chat', json={'message': 'What are my basic rights?', 'language': 'en'})
    assert r.status_code == 200
    data = r.json()
    assert isinstance(data['answer'], str) and len(data['answer']) > 20
    assert data['from_knowledge_base'] is True
