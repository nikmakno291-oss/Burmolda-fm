# BURMOLDA FM

BURMOLDA FM is a two-app internet radio platform.

- **Listener (Android):** browse public stations, listen to live radio, and join station chat using only a display name (no listener account or password).
- **Studio (Windows):** manage a station, select an available internal channel (1–9000), prepare playlists and configure an AI presenter.
- **Server:** station directory, live audio delivery, guest chat, weather announcements and text-to-speech.

## Visual direction
A shared midnight-navy interface, electric-blue accents, clear typography, restrained glow, and a live audio-wave motif. Listener is simple and playback-first; Studio is a broadcast console.

## Listener experience
- First launch asks for a display name only. It is saved locally on the device.
- No email, password or listener registration.
- Public station chat; messages display the chosen name.
- Chat reading by the station's AI presenter is optional and can be switched off.
- Weather and scheduled announcements can be spoken between music tracks.
- Moderation, rate limits, report/block tools and privacy protections are required before public chat launch.

## AI voice and weather direction
- Evaluate Piper TTS as the first self-hosted/offline-friendly Russian speech engine; check the specific voice model's licence before bundling it.
- Weather data can use Open-Meteo for a non-commercial first version, with required attribution.
- The presenter should never interrupt a song: queue speech and play it only between tracks.
- Do not clone a real person's voice without their explicit permission.

## Important product rules
- Channel numbers are internal BURMOLDA FM identifiers, not real-world FM frequencies.
- Every channel number is globally unique.
- All published stations appear in the public directory.
- Studio access is granted by a one-use invitation key issued after manual review.
- One approved Studio account starts with one station. Additional station slots are granted manually after payment confirmation.
- Studio account, station, playlist and presenter settings must persist after app restart.
- Listener does not require an account; the nickname is a local guest identity, not verified identity.

## Repository layout
- `listener/` — Flutter Android listener app.
- `studio/` — Flutter Windows studio app.
- `server/` — FastAPI backend starter.
- `docs/VOICE_CHAT_SPEC.md` — voice, weather, chat and moderation design.

## Current stage
This is a development scaffold. The UI and product rules are being established. Live streaming, persistent database storage, guest chat transport, moderation, weather integration and TTS generation still need implementation and testing before public use. The current API uses temporary in-memory storage and is not suitable for production.

## Build
The GitHub Actions workflow builds an Android APK for Listener and a Windows build for Studio.
