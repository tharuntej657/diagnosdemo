# DiagnoSphereX — Clear Liquid Glass UI (v1.1.0)

Flutter app with transparent, unblurred glass surfaces, custom Impeller refraction, subtle chromatic edge separation, and device-tilt reflections.

## Build the APK
1. Replace the contents of your GitHub repo with this folder (keep the hidden `.github` folder).
2. Actions → **Build Android APK** → Run workflow (≈6–8 min). Download `DiagnoSphereX-apk`.
3. Optional: push a tag like `v1.1.0` and the APK is attached to a GitHub Release automatically.

Locally: `flutter create --platforms=android --org in.diagnospherex --project-name diagnospherex .` then `flutter pub get && flutter build apk --release` (restore `lib/` and `pubspec.yaml` if `create` overwrites them).

## What changed
- `lib/liquid.dart`: the shared glass engine — clear backdrop refraction, transparent surfaces, superellipse corners, crisp chromatic bevels, spring press physics, and pointer-following highlights.
- `shaders/clear_lens.frag`: the Impeller fragment shader that bends the visible backdrop and subtly separates edge colors without blurring.
- Floating **LiquidTabBar** with a draggable puck (icons recolour inside it), glass top bar, glass sidebar (tablet), glass avatar menu.
- **LiquidToggle**, **LiquidSlider**, **LiquidSegmented** (sliding puck), glass buttons/chips/pills/progress, glass dialogs, bottom sheets, toasts, text fields.
- Settings → **Clear Lens Effects**: refraction on/off, tilt highlights, and reflection intensity.
- Page and opening-screen transitions use restrained motion to preserve the live backdrop effect.
- Edge-to-edge system bars; repaint boundaries so the drifting background doesn't repaint the UI.

Not changed: app logic, demo data, file picking (still the demo upload, as in the released APK).

The backdrop shader filter requires Flutter's Impeller renderer (the default on supported iOS and Android devices). Other rendering backends retain the clear glass tint and edge reflections, but don't apply backdrop refraction.
