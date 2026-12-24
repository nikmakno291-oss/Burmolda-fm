# BURMOLDA FM

BURMOLDA FM is a two-app internet radio platform.

- **Listener (Android):** browse the public station directory and listen to a station.
- **Studio (Windows):** manage a station, select an available internal channel (1–9000), prepare playlists and configure an AI presenter.

## Visual direction
A shared midnight-navy interface, electric-blue accents, clear typography, restrained glow, and a live audio-wave motif. Listener is simple and playback-first; Studio is a dense broadcast console.

## Repository layout
- `listener/` — Flutter Android listener app.
- `studio/` — Flutter Windows studio app.
- `server/` — backend starter.

## Important product rules
- Channel numbers are internal BURMOLDA FM identifiers, not real-world FM frequencies.
- Every channel number is globally unique.
- All published stations appear in the public directory.
- Studio access is granted by a one-use invitation key issued after manual review.
- One approved account starts with one station. Additional station slots are granted manually after payment confirmation.
- Account, station, playlist and presenter settings must persist after app restart.

## Current stage
This is the first application scaffold. The screens establish the product direction; live streaming, secure account authentication, key redemption, database-backed channel reservations, audio upload/streaming and AI voice integration still need implementation and testing before public use.

## Build
The GitHub Actions workflow builds an Android APK for Listener and a Windows build for Studio.
