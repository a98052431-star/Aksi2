# Android export notes

The project contains an Android export preset named `Android`. It targets package `com.akai.thelastshadow`, landscape orientation, ARM64, Android API 28+ and target API 35. The debug GitHub workflow installs Godot 4.3.0 export templates and Android SDK components automatically.

For local exports, install the matching Godot 4.3.0 export templates and configure the Android SDK path in Godot Editor → Editor Settings → Export → Android. No network permission is requested by the game.

The release workflow currently expects the standard Android signing secrets documented in the root README. Configure the release keystore in the Android export preset before relying on a signed store release; signing credentials must never be committed.
