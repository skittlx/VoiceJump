# VoiceJump

VoiceJump is an experimental Geometry Dash Geode mod intended to let microphone sound trigger a jump.

## Project status

**Early development — not ready to install yet.**

The repository now includes:
- `core/` — portable sound-level detection logic.
- `geode/` — initial Geode mod scaffold targeting Geometry Dash 2.2091 and Geode v6.2.0.

The current Geode entry point only confirms that the mod loads. It does **not** yet request microphone access or trigger jumps. iOS microphone permission and audio capture inside the Geometry Dash process still need to be verified before those features can be implemented safely and reliably.

## Planned behavior

- Detect sound locally from the microphone.
- Trigger the Geometry Dash jump input when sound is detected.
- Provide a sensitivity setting.
- Target zero cooldown, while preventing one sustained sound from causing unintended repeated triggers.

## Build notes

The Geode project uses the standard Geode SDK CMake setup. Set the `GEODE_SDK` environment variable to your installed SDK directory, then build with the Geode CLI for the target platform.

The portable core can also be built separately:

```sh
cmake -S core -B build
cmake --build build
```

## Privacy

Microphone access should be requested only when VoiceJump is enabled. Audio should be processed locally; VoiceJump does not need to record or upload conversations.

## Roadmap

1. Verify the Geode scaffold builds for supported targets.
2. Confirm whether iOS Geometry Dash can grant a Geode mod microphone access with an appropriate usage description.
3. Add local microphone capture and sensitivity settings.
4. Connect distinct sound events to the in-game jump action.
5. Test on iOS before claiming device compatibility.

## License

MIT. See [LICENSE](LICENSE).
