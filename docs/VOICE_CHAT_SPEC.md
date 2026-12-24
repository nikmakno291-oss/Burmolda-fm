# BURMOLDA FM — AI voice, weather and guest chat

## Guest listener identity
- Listener registration is not required.
- On first launch, ask for a display name only.
- Store the nickname locally on the device.
- When connecting to chat, the server issues a short-lived guest session token; this is not an account and does not require email or password.
- A nickname is not proof of identity. Do not present it as verified.

## Public station chat
- Each public station has its own chat room.
- Messages include nickname, text and server timestamp.
- Add per-session rate limits, message length limits, anti-spam checks, report and mute/block controls.
- Filter links and attempts to post phone numbers, home addresses or other private contact details.
- Provide moderation controls for station owners and platform administrators.
- Do not let the AI read every message by default. Reading chat is an explicit station setting and should only speak messages that pass moderation.
- Do not expose guest session tokens or internal moderation data to clients.

## AI presenter pipeline
1. Studio owner configures announcements and optional automatic segments.
2. Server obtains factual inputs (weather/news) and creates a short script.
3. Text is checked for length and unsafe/private content.
4. TTS engine generates speech audio and caches it.
5. Speech is queued in the station playout scheduler.
6. Scheduler inserts it only between tracks; never interrupt a song.
7. Listener receives the same mixed station stream as all other listeners.

## First TTS candidate
Evaluate Piper as the first low-cost/self-hosted TTS option. It supports local neural speech synthesis; a Russian voice is available in the ecosystem. Confirm the exact model's licence and redistribution terms before shipping it. Keep voice selection configurable so another engine can be added later. No real person's voice should be cloned without explicit permission.

## Weather
- Use Open-Meteo for the initial non-commercial prototype.
- Obtain a location selected by the station owner (city or coordinates); do not silently use a listener's precise location.
- Cache forecast results and refresh periodically rather than requesting weather for every listener.
- Add required Open-Meteo / CC BY 4.0 attribution in the app or station information.
- Weather scripts must include the location and forecast time so listeners know what they refer to.

## Moderation and user controls
- Chat speech is off by default for listeners/stations until enabled.
- Allow listeners to mute AI speech locally.
- Allow station owners to disable chat reading, weather segments, or all AI announcements.
- Add profanity/spam moderation, report controls and administrator review before public launch.
- Do not read personal data or unmoderated user submissions on air.

## API outline (to implement)
- `POST /guest-sessions` — create guest session from display name; no account.
- `GET /stations/{channel}/chat` — fetch recent public messages.
- `POST /stations/{channel}/chat` — submit a message with guest session token.
- `POST /stations/{channel}/chat/{message_id}/report` — report a message.
- `GET /stations/{channel}/weather` — return cached forecast summary.
- `POST /studio/stations/{channel}/announcements` — owner schedules text for speech.
- `GET /voices` — list available TTS voices.

The current app chat is a local UI prototype only. It does not yet send messages to a server, and the weather/voice switches are not yet connected to real services.
