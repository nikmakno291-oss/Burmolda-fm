# BURMOLDA FM — Guest chat API

The backend now provides a first shared chat implementation using SQLite.

## Start locally

```bash
cd server
python -m pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

The API will create `burmolda.db` beside `main.py`. Set
`BURMOLDA_DB_PATH` to choose another database location.

## Endpoints

- `GET /health` — development health check.
- `GET /stations/{channel}/chat?limit=50` — latest messages.
- `GET /stations/{channel}/chat?after_id=123` — messages newer than an ID.
- `POST /stations/{channel}/chat` — publish a guest message.

Example request:

```json
{
  "nickname": "Радиослушатель",
  "message": "Всем привет!"
}
```

Channels are internal IDs from 1 to 9000. The same channel number has one
shared chat for all connected listeners. No listener account or password is
required; the client supplies a display name.

## Current limitations

- The mobile UI is not connected to these endpoints yet.
- The current throttle is in-memory and keyed by client IP; it is only a
  lightweight development safeguard, not production anti-spam protection.
- Messages are stored in SQLite and survive server restarts.
- HTTPS, shared rate limiting, moderation/report tools, backups and Studio
  authorization must be completed before public deployment.
