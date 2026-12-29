# VoiceJump

VoiceJump is an accessibility-style experiment for Geometry Dash: detect a sound from the microphone and use it as a jump trigger where the platform allows game input.

## Project status

**Early development — not ready to install yet.**

The repository is being organized around a shared sound-detection core and separate platform integrations.

| Platform | Current feasibility |
| --- | --- |
| Windows / macOS / Linux | Possible through a desktop integration that can send game input, subject to the game's and operating system's rules. |
| Android | May be possible with a compatible game/mod integration and microphone permission. |
| iPhone / iOS | A normal App Store companion app cannot directly tap or control another app. iOS support for the App Store version of Geometry Dash is therefore not currently promised. |

A shared codebase does not mean one identical plugin can run on every device. Each platform needs its own microphone and input integration.

## Planned structure

- `core/` — portable sound-level detection logic.
- `desktop/` — desktop microphone and game-input integration.
- `android/` — Android-specific integration, if supported.
- `ios/` — feasibility research only until a permitted integration exists.
- `geode/` — Geode mod integration for supported platforms.

## Build the core

The core is a small C++ library with no third-party dependencies:

```sh
cmake -S core -B build
cmake --build build
```

## Privacy

Microphone access should be requested only when the feature is enabled. Audio should be processed locally; VoiceJump does not need to record or upload conversations.

## Roadmap

1. Build and test the portable sound-level detector.
2. Add a desktop microphone adapter and adjustable sensitivity.
3. Connect detected sound events to a supported Geometry Dash input integration.
4. Investigate Android support.
5. Revisit iOS only if a permitted way to interact with the game becomes available.

## License

MIT. See [LICENSE](LICENSE).
