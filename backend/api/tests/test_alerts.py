
def auth_dispatcher(client):
    r = client.post('/provider/login', json={'username': 'dispatcher_demo', 'password': 'demo-dispatch-123'})
    assert r.status_code == 200
    return r.json()['access_token']


def test_alert_create_cancel_and_dispatcher_view(client):
    # create
    r = client.post('/alerts', json={'lat': 9.01, 'lng': 38.76, 'accuracy_m': 20, 'client_token': 'tok-1', 'contact': {'nickname': 'Demo'}})
    assert r.status_code == 200
    body = r.json()
    code = body['code']
    assert body['status'] == 'received'

    # duplicate send should not create a different alert
    r2 = client.post('/alerts', json={'lat': 9.01, 'lng': 38.76, 'accuracy_m': 20, 'client_token': 'tok-1'})
    assert r2.status_code == 200
    assert r2.json()['code'] == code

    # dispatcher can list
    token = auth_dispatcher(client)
    r3 = client.get('/dispatch/alerts', headers={'Authorization': f'Bearer {token}'})
    assert r3.status_code == 200
    alerts = r3.json()
    assert any(a['code'] == code for a in alerts)

    # cancel
    r4 = client.post(f'/alerts/{code}/cancel')
    assert r4.status_code == 200
    assert r4.json()['status'] == 'cancelled'

    # updates after closure rejected
    r5 = client.post(f'/alerts/{code}/location', json={'lat': 9.02, 'lng': 38.77})
    assert r5.status_code == 409


def test_dispatch_role_check(client):
    # provider token should not access dispatch
    login = client.post('/provider/login', json={'username': 'provider_health', 'password': 'demo-health-123'})
    token = login.json()['access_token']
    r = client.get('/dispatch/alerts', headers={'Authorization': f'Bearer {token}'})
    assert r.status_code == 403
