# Android display correction

## Reported issue
The installed game was shown in portrait orientation with a narrow landscape viewport letterboxed across the middle of the phone screen.

## Fix
- Force Android orientation to landscape, matching the 1280×720 battlefield and its HUD layout.
- Keep the existing 16:9 viewport and canvas-items scaling so the fixed-position battle controls remain in their intended layout.

## Verification
A fresh Android APK build is required. A successful export confirms packaging only; visual confirmation still requires installing and opening the APK on a real device.
