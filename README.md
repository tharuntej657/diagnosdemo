# DiagnoSphereX — Liquid Glass UI (v1.1.0)

Flutter app. This version restyles the whole UI with a Flutter port of the **Convx liquid-glass** look.

## Build the APK
1. Replace the contents of your GitHub repo with this folder (keep the hidden `.github` folder).
2. Actions → **Build Android APK** → Run workflow (≈6–8 min). Download `DiagnoSphereX-apk`.
3. Optional: push a tag like `v1.1.0` and the APK is attached to a GitHub Release automatically.

Locally: `flutter create --platforms=android --org in.diagnospherex --project-name diagnospherex .` then `flutter pub get && flutter build apk --release` (restore `lib/` and `pubspec.yaml` if `create` overwrites them).

## What changed
- `lib/liquid.dart` (new): the glass engine — blur + vibrancy, superellipse corners, specular edge highlight lit by device tilt, inner lens glow, spring press physics, pointer-following highlight.
- Floating **LiquidTabBar** with a draggable puck (icons recolour inside it), glass top bar, glass sidebar (tablet), glass avatar menu.
- **LiquidToggle**, **LiquidSlider**, **LiquidSegmented** (sliding puck), glass buttons/chips/pills/progress, glass dialogs, bottom sheets, toasts, text fields.
- Settings → **Liquid Glass**: effects on/off (battery saver), tilt highlight, glass intensity.
- Page/route transitions slide instead of fade (a fade layer would blank the glass blur).
- Edge-to-edge system bars; repaint boundaries so the drifting background doesn't repaint the UI.

Not changed: app logic, demo data, file picking (still the demo upload, as in the released APK).

Glass tokens come from Convx's `GlassTintTokens` (dark: white @15%, light: #F5F5F7 @40%, saturation 1.7/1.5). Convx is GPL-3.0 and Kyant0/backdrop is Apache-2.0 — check the licence implications before distributing.
