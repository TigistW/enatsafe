def test_health(client):
    r = client.get('/health')
    assert r.status_code == 200
    assert r.json() == {'status': 'ok'}


def test_services_sorted_and_fictional(client):
    r = client.get('/services?lat=9.01&lng=38.76')
    assert r.status_code == 200
    data = r.json()
    assert len(data) >= 1
    assert data[0]['is_fictional'] is True
    assert data[0]['verified'] is False
    # sorted by distance_km when lat/lng provided
    dists = [d['distance_km'] for d in data]
    assert dists == sorted(dists)
