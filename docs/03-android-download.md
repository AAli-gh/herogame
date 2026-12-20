# Android APK downloads

The GitHub Actions workflow `.github/workflows/android-apk.yml` exports a debug APK whenever code is pushed to `main`.

## Download on a phone
1. Open the repository's **Releases** page:
   https://github.com/AAli-gh/herogame/releases/latest
2. Under **Assets**, tap `HeroGame.apk`.
3. Open the downloaded APK and approve installation if Android asks for permission to install apps from that browser/file manager.

## Build details
- Export preset: `Android Debug`
- Package ID: `com.aaligh.herogame`
- Architecture: ARM64
- Signing: Godot CI debug keystore
- Build type: debug/testing only

The debug APK is for direct testing. A Play Store release needs a private release keystore and a signed release build. Never commit signing keys or passwords to this public repository.

If a workflow run fails, open the repository's **Actions** tab and inspect the latest **Build Android APK** run. A release download is published only after a successful export.
