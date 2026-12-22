# AKAI — THE LAST SHADOW (赤い影)

An original, sumi-e inspired 2.5D Japanese dark-fantasy action-adventure prototype built with Godot 4. The project targets landscape Android devices and is designed around painted silhouettes, layered mountain ranges, red maple leaves, a wandering protagonist, horse travel, and story exploration.

> **Project status:** playable vertical-slice foundation / early development. The repository includes working foundational gameplay and build automation, not a finished premium commercial game. Original procedural vector-like artwork is used in this first milestone; bespoke high-resolution character sheets, animation atlases, final music, and device-tested performance profiles remain future production tasks.

## Visual identity

- Ink-black `#090909`, charcoal `#202020`, warm ivory `#E8DFCF`, and vermilion `#B51220`.
- Layered hand-drawn mountain silhouettes, a red sun, a pagoda, bamboo, bridge and drifting leaves.
- Landscape 2.5D composition using Godot's 2D renderer and parallax-like movement.
- No third-party commercial game assets are included.

## Features in this milestone

- Main menu, character information, world scroll, settings, credits and pause screens.
- Playable Akira character with walking, running, jumping, dodge and a simple action effect.
- Mount/dismount and a basic rideable horse representation.
- Three mission data entries; the first mission has a working objective counter.
- Touchscreen controls and keyboard fallback (`A/D` or arrows, `Space`, `E`, `Shift`, `Esc`).
- Health/stamina HUD, local JSON save/resume, language selection and graphics/audio setting storage.
- English, Persian and Japanese UI strings.
- GitHub Actions debug and release build workflows.

## Requirements

- Godot **4.3.0 stable** (matching version used by CI; a newer compatible Godot 4 release may require updating CI and export templates together).
- For local Android export: Android SDK platform 35, build-tools 35.0.0, platform-tools, and Java 17.
- Godot 4.3.0 Android export templates.
- Git and optionally Git LFS if large binary art/audio files are added later.

No third-party Godot plugins are required.

## Run locally

1. Install Godot 4.3.0 stable from the official Godot download page.
2. Extract or clone this repository.
3. Open `project.godot` in Godot Project Manager.
4. Allow the editor to import the project.
5. Press **F6** for the main scene or **F5** to run the project.
6. On desktop, move with `A/D` or arrow keys, jump with `Space`, interact with `E`, run with `Shift`, and pause with `Esc`.
7. On a touchscreen, use the on-screen directional and action buttons.

## Android export locally

1. Install Android Studio / Android SDK and Java 17.
2. Install Godot 4.3.0 export templates from **Editor → Manage Export Templates**.
3. In Godot, open **Editor Settings → Export → Android** and set the Android SDK paths.
4. Open **Project → Export**, select the `Android` preset, and export a debug APK.
5. The preset uses package ID `com.akai.thelastshadow`, landscape orientation, ARM64, minimum API 28 and target API 35.

The debug preset is intended to use Godot's debug signing configuration. A successful APK has not been produced in this authoring environment because Godot and the Android SDK are not installed here.

## Upload to GitHub

1. Create an empty GitHub repository named `AKAI-THE-LAST-SHADOW`.
2. Upload the contents of this ZIP directly into the repository root. The `project.godot` file and `.github` folder must be at the root (do not upload an extra enclosing `akai_project` folder).
3. Commit and push to the `main` branch.
4. GitHub Actions is enabled automatically for repositories that allow Actions.
5. If you later add large binary assets, install Git LFS and track only those formats that benefit from it. The current source project does not require LFS.

## Generate a debug APK with GitHub Actions

1. Push to `main` or open a pull request, or use **Actions → Android Debug Build → Run workflow**.
2. Wait for the workflow to finish.
3. Open the successful workflow run.
4. Under **Artifacts**, download `akai-android-debug-apk`.
5. Extract `akai-debug.apk` and install it on a compatible Android device. Android may ask you to allow installation from the file manager/browser used to open the APK.

The workflow downloads Godot 4.3.0 and its matching export templates into Godot's exact `4.3.stable` template directory, uses android-actions/setup-android v4 (which no longer requests the removed legacy `tools` SDK package), installs Java 17 and Android SDK 35, imports the project headlessly, exports the APK, checks the APK archive, and uploads it as an artifact.

## Signed release builds

The release workflow supports manual execution and tags matching `v*`. Configure these repository Actions secrets:

- `ANDROID_KEYSTORE_BASE64`: base64-encoded release keystore file.
- `ANDROID_KEYSTORE_PASSWORD`: keystore password.
- `ANDROID_KEY_ALIAS`: signing key alias.

Generate and protect your own keystore. Never commit the keystore or passwords. Store the base64 value as a GitHub Secret, not a repository variable. The Godot Android preset exposes one release-password field, so use the same password for the keystore and key alias. The workflow injects the keystore path, alias and password into the preset on the runner only. Verify the signature and test the APK/AAB on target devices before distribution.

## Localization

The current prototype centralizes menu and HUD strings in `scripts/core/localization.gd`. The language codes are `en`, `fa`, and `ja`. Persian strings are supplied and the UI is intended to use RTL layout, but final Persian shaping/font fallback and full RTL QA still require bundled licensed fonts and testing on device. Japanese glyph coverage also depends on the Android/system font fallback until a licensed Japanese font is bundled.

## Save data

Save data is stored at `user://akai_save.json`. It includes language, player X position, horse state, mission progress, volume and graphics preference. If a save file is missing or invalid, the game starts with defaults.

## Performance profiles

The settings screen stores Low / Medium / High selection. In this milestone this is a persisted preference only; dynamic renderer quality scaling, device benchmarking and measured 30/60 FPS profiles are not yet implemented.

## Testing and known limitations

See [`TESTING.md`](TESTING.md). The project has not been run in Godot in this environment because the Godot executable is unavailable. Consequently no claim is made that the scene import, GDScript parse, Android export, APK installation, or physical-device behavior has passed. The GitHub workflow is provided to perform the first real engine/export validation.

## License

The source code is provided under the MIT License. Original procedural artwork in this repository is included under the same license. If third-party fonts, sound, music, or art are added later, include their licenses and attribution separately.


## Supplied reference artwork and audio integration

The three supplied WebP illustrations are included in `assets/backgrounds/`. The main menu uses the supplied title composition; gameplay uses the two supplied horseback/castle compositions as alternating scene plates, with the live player and HUD rendered by Godot over them.

The supplied MP3s are included in `assets/music/`. The menu uses the selected Way of the Samurai vocal track. Gameplay chooses randomly among the supplied Suzume, Way of the Samurai vocal, and instrumental tracks, then selects another random track when playback finishes. A short supplied enemy vocal is triggered occasionally and probabilistically. Original generated wind, river, footstep, and ink-transition sounds are in `assets/sfx/`.

See `assets/ASSET_CREDITS.md` for the supplied-asset list and important music licensing notes. The project owner must verify rights before public distribution.


## Game icon
The launcher/project icon is `icon.png` (512×512), created from the approved AKAI samurai character artwork. Android export uses the same PNG via `icons/icon`.
