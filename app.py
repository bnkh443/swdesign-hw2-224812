import os
from flask import Flask

app = Flask(__name__)
VERSION = "0.2.0"
SEAT_FLOOR = os.getenv("FEATURE_SEAT_FLOOR","off") == "on"


SEATS = [
    {"id": "A1", "floor": 1, "free": True},
    {"id": "A2", "floor": 1, "free": False},
    {"id": "B1", "floor": 2, "free": True},
    {"id": "B2", "floor": 2, "free": False},
]

@app.get("/health")
def health():
    return {"status": "fail", "version": VERSION}

@app.get("/seats")
def seats():
    if SEAT_FLOOR:
        free = [{"id": s["id"], "floor": s["floor"]} for s in SEATS if s["free"]]
    else:
        free = [s["id"] for s in SEATS if s["free"]]
    return {"seats": free}

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
