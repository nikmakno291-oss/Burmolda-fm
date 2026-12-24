"""BURMOLDA FM API starter.

This is a development scaffold only. Before public deployment, add durable
storage, password/session security, rate limiting, audit logs, and payment review.
"""
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

app = FastAPI(title="BURMOLDA FM API", version="0.1.0")

# Temporary in-memory registry. Replace with a transactional database before launch.
stations: dict[int, dict] = {}

class StationCreate(BaseModel):
    owner_id: str = Field(min_length=1, max_length=80)
    name: str = Field(min_length=2, max_length=80)
    channel: int = Field(ge=1, le=9000)

@app.get("/health")
def health():
    return {"service": "BURMOLDA FM", "status": "development"}

@app.get("/stations")
def list_stations():
    return [{"channel": n, **s} for n, s in sorted(stations.items()) if s["public"]]

@app.get("/channels/{channel}")
def check_channel(channel: int):
    if not 1 <= channel <= 9000:
        raise HTTPException(400, "Номер должен быть от 1 до 9000")
    return {"channel": channel, "available": channel not in stations}

@app.post("/stations")
def create_station(data: StationCreate):
    if data.channel in stations:
        raise HTTPException(409, "Эта частота уже занята")
    owned = sum(1 for s in stations.values() if s["owner_id"] == data.owner_id)
    if owned >= 1:
        raise HTTPException(403, "Для дополнительной станции требуется отдельное разрешение")
    stations[data.channel] = {
        "owner_id": data.owner_id,
        "name": data.name,
        "public": True,
    }
    return {"channel": data.channel, "name": data.name, "status": "created"}

@app.delete("/stations/{channel}")
def delete_station(channel: int):
    if channel not in stations:
        raise HTTPException(404, "Станция не найдена")
    del stations[channel]
    return {"status": "deleted", "channel": channel}
