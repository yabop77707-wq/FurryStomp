# FurryStomp

A small original 3D city-smashing sandbox for Android, inspired by the broad giant-monster destruction genre. This project does not include Pawperty Damage code, characters, models, textures, or other proprietary assets.

## Current prototype

- Third-person 3D city scene with procedural buildings.
- A stylized original creature placeholder.
- Buildings disappear when hit by stomp, punch, and throw actions.
- Destruction score increases player size.
- Touch controls for movement and attacks.
- Android APK export through GitHub Actions.

## Build the Android APK

1. Open the **Actions** tab in this repository.
2. Select **Build Android APK**.
3. Press **Run workflow** (or push a change to the main branch).
4. When the workflow succeeds, download **FurryStomp-Android** from the workflow run's Artifacts, or get the APK from the **android-latest** pre-release in Releases.

The APK is a debug-signed test build. Android may ask you to allow installation from the browser or file manager.

## Controls

- Arrow buttons: move.
- **ТОПОТ**: area stomp.
- **УДАР**: close-range punch.
- **БРОСОК**: larger-radius attack.

## Technology

- Godot Engine 4.3
- GDScript
- GitHub Actions Android export

## License

Game code in this repository is provided under the MIT License. Any future third-party assets must be added only with licenses that permit redistribution.
