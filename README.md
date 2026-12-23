# DiagnoSphereX — Clear Liquid Glass UI (v1.1.0)

Flutter app with light appearance by default, optional dark/system themes, clear-glass refraction on Impeller, and an interactive lens introduction.

## Build the APK
1. Keep the repository's `.github` folder when updating the source.
2. Actions → **Build Android APK** → Run workflow (≈6–8 min). Download `DiagnoSphereX-apk`.
3. Optionally push a tag such as `v1.1.0` to attach the APK to a GitHub Release.

Locally, run `flutter create --platforms=android --org in.diagnospherex --project-name diagnospherex .` if the Android platform folder is missing, then run `flutter pub get`, `dart run flutter_launcher_icons`, and `flutter build apk --release`. Restore `lib/` and `pubspec.yaml` if `flutter create` overwrites them.

## What changed
- `lib/liquid.dart`: reusable glass surfaces with Impeller refraction, a blur fallback, soft edge reflections, spring press physics, and pointer-following highlights.
- `shaders/clear_lens.frag`: subtly bends the backdrop without RGB channel separation or duplicated-looking text.
- `shaders/liquid_lens.frag`: powers the welcome lens with curved magnification, touch deformation, elastic ripples, and restrained spectral edge lighting.
- The welcome experience introduces the brand through an interactive lens and continues into the existing sign-in flow. The Android launcher icon uses the original `assets/logo.png`.
- Settings → **Theme**: Light (default), Dark, or System. Theme changes apply immediately.
- Floating **LiquidTabBar** with a draggable puck, glass top bar, tablet sidebar, and avatar menu.
- **LiquidToggle**, **LiquidSlider**, **LiquidSegmented**, glass buttons, dialogs, bottom sheets, toasts, and text fields.
- Settings → **Clear Lens Effects**: refraction on/off, tilt highlights, and reflection intensity.
- Page transitions use restrained motion to preserve the live backdrop effect.
- Edge-to-edge system bars and repaint boundaries keep the drifting background from repainting the full UI.

Authentication, document uploads, and report analysis remain demo-only because this project has no configured backend or Google/Apple identity providers. The authentication screen warns users not to enter real credentials; its demo action only opens local sample data. No provider buttons are shown until real integrations are configured.

The backdrop shader filter requires Flutter's Impeller renderer (the default on supported iOS and Android devices). Other rendering backends retain transparent surfaces and edge reflections, but do not apply backdrop refraction.
