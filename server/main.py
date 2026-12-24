"""BURMOLDA FM API.

Development backend with SQLite-backed station directory and guest chat.
Before public launch, add authenticated Studio permissions, production
rate limiting, backups, HTTPS and operational monitoring.
"""
import os
import sqlite3
import time
from pathlib import Path
from datetime import datetime, timezone

from fastapi import FastAPI, HTTPException, Query, Request
from pydantic import BaseModel, Field

app = FastAPI(title="BURMOLDA FM API", version="0.2.0")

DB_PATH = Path(os.getenv("BURMOLDA_DB_PATH", str(Path(__file__).with_name("burmolda.db"))))
_last_message_at: dict[str, float] = {}


def connect_db():
    connection = sqlite3.connect(DB_PATH, timeout=10)
    connection.row_factory = sqlite3.Row
    return connection


def init_db():
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    with connect_db() as db:
        db.execute("""
            CREATE TABLE IF NOT EXISTS stations (
                channel INTEGER PRIMARY KEY,
                owner_id TEXT NOT NULL,
                name TEXT NOT NULL,
                is_public INTEGER NOT NULL DEFAULT 1
            )
        """)
        db.execute("""
            CREATE TABLE IF NOT EXISTS chat_messages (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                channel INTEGER NOT NULL,
                nickname TEXT NOT NULL,
                message TEXT NOT NULL,
                created_at TEXT NOT NULL
            )
        """)
        db.execute(
            "CREATE INDEX IF NOT EXISTS idx_chat_channel_id "
            "ON chat_messages(channel, id)"
        )


init_db()


class StationCreate(BaseModel):
    owner_id: str = Field(min_length=1, max_length=80)
    name: str = Field(min_length=2, max_length=80)
    channel: int = Field(ge=1, le=9000)


class ChatMessageCreate(BaseModel):
    nickname: str = Field(min_length=1, max_length=24)
    message: str = Field(min_length=1, max_length=300)


def validate_channel(channel: int):
    if not 1 <= channel <= 9000:
        raise HTTPException(400, "Номер канала должен быть от 1 до 9000")


@app.get("/health")
def health():
    return {"service": "BURMOLDA FM", "status": "development", "version": "0.2.0"}


@app.get("/stations")
def list_stations():
    with connect_db() as db:
        rows = db.execute(
            "SELECT channel, name FROM stations WHERE is_public = 1 ORDER BY channel"
        ).fetchall()
    return [dict(row) for row in rows]


@app.get("/channels/{channel}")
def check_channel(channel: int):
    validate_channel(channel)
    with connect_db() as db:
        row = db.execute(
            "SELECT 1 FROM stations WHERE channel = ?", (channel,)
        ).fetchone()
    return {"channel": channel, "available": row is None}


@app.post("/stations")
def create_station(data: StationCreate):
    with connect_db() as db:
        owned = db.execute(
            "SELECT COUNT(*) FROM stations WHERE owner_id = ?", (data.owner_id,)
        ).fetchone()[0]
        if owned >= 1:
            raise HTTPException(403, "Для дополнительной станции требуется отдельное разрешение")
        try:
            db.execute(
                "INSERT INTO stations(channel, owner_id, name, is_public) VALUES (?, ?, ?, 1)",
                (data.channel, data.owner_id, data.name),
            )
        except sqlite3.IntegrityError:
            raise HTTPException(409, "Этот номер канала уже занят")
    return {"channel": data.channel, "name": data.name, "status": "created"}


@app.delete("/stations/{channel}")
def delete_station(channel: int):
    validate_channel(channel)
    with connect_db() as db:
        cursor = db.execute("DELETE FROM stations WHERE channel = ?", (channel,))
        if cursor.rowcount == 0:
            raise HTTPException(404, "Станция не найдена")
    return {"status": "deleted", "channel": channel}


@app.get("/stations/{channel}/chat")
def get_chat_messages(
    channel: int,
    after_id: int = Query(default=0, ge=0),
    limit: int = Query(default=50, ge=1, le=100),
):
    """Return recent messages, or only messages newer than after_id."""
    validate_channel(channel)
    with connect_db() as db:
        if after_id:
            rows = db.execute(
                """SELECT id, channel, nickname, message, created_at
                   FROM chat_messages
                   WHERE channel = ? AND id > ?
                   ORDER BY id ASC LIMIT ?""",
                (channel, after_id, limit),
            ).fetchall()
        else:
            rows = db.execute(
                """SELECT id, channel, nickname, message, created_at
                   FROM (
                     SELECT id, channel, nickname, message, created_at
                     FROM chat_messages WHERE channel = ?
                     ORDER BY id DESC LIMIT ?
                   ) ORDER BY id ASC""",
                (channel, limit),
            ).fetchall()
    return {"messages": [dict(row) for row in rows]}


@app.post("/stations/{channel}/chat", status_code=201)
def post_chat_message(channel: int, data: ChatMessageCreate, request: Request):
    validate_channel(channel)
    nickname = data.nickname.strip()
    message = data.message.strip()
    if not nickname or not message:
        raise HTTPException(422, "Имя и сообщение не должны быть пустыми")

    # Lightweight development throttle. Replace with a shared limiter before launch.
    client_key = request.client.host if request.client else "unknown"
    now = time.monotonic()
    previous = _last_message_at.get(client_key, 0.0)
    if now - previous < 2.0:
        raise HTTPException(429, "Подожди немного перед следующим сообщением")
    _last_message_at[client_key] = now

    created_at = datetime.now(timezone.utc).isoformat()
    with connect_db() as db:
        cursor = db.execute(
            """INSERT INTO chat_messages(channel, nickname, message, created_at)
               VALUES (?, ?, ?, ?)""",
            (channel, nickname, message, created_at),
        )
        message_id = cursor.lastrowid

    return {
        "id": message_id,
        "channel": channel,
        "nickname": nickname,
        "message": message,
        "created_at": created_at,
    }
