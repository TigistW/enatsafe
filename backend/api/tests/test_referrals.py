
def test_referral_flow_and_privacy(client):
    # create referral
    payload = {
        'service_id': 1,
        'consented_fields': {
            'nickname': 'Demo User',
            'preferred_language': 'en',
            'phone': '+251110000099',
            'should_not_store': 'secret'
        }
    }
    r = client.post('/referrals', json=payload)
    assert r.status_code == 200
    body = r.json()
    assert 'reference_code' in body
    assert body['status'] == 'sent'
    code = body['reference_code']

    # survivor status endpoint returns status only
    r2 = client.get(f'/referrals/{code}/status')
    assert r2.status_code == 200
    assert r2.json() == {'status': 'sent', 'is_fictional': True}

    # provider login
    login = client.post('/provider/login', json={'username': 'provider_health', 'password': 'demo-health-123'})
    assert login.status_code == 200
    token = login.json()['access_token']

    # provider can see consented fields
    r3 = client.get('/provider/referrals', headers={'Authorization': f'Bearer {token}'})
    assert r3.status_code == 200
    items = r3.json()
    assert len(items) == 1
    fields = items[0]['consented_fields']
    assert fields['nickname'] == 'Demo User'
    assert 'should_not_store' not in fields

    # status update
    ref_id = items[0]['id']
    r4 = client.patch(f'/provider/referrals/{ref_id}/status', json={'status': 'seen'}, headers={'Authorization': f'Bearer {token}'})
    assert r4.status_code == 200
    assert r4.json()['status'] == 'seen'

    # survivor sees updated status but still no fields
    r5 = client.get(f'/referrals/{code}/status')
    assert r5.json()['status'] == 'seen'
    assert 'consented_fields' not in r5.json()
