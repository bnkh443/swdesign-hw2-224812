from app import app

def test_health():
    data = app.test_client().get("/health").get_json()
    assert data["status"] == "ok"

def test_seats_only_free():
    data = app.test_client().get("/seats").get_json()
    assert data["seats"] == ["A1", "B1"]
