# DiagnoSphereX — Liquid Glass UI (v1.1.0)

Flutter app with light appearance by default, optional dark/system themes, clear-glass refraction on Impeller, and an adaptive blur fallback.

## Build the APK
1. Replace the contents of your GitHub repo with this folder (keep the hidden `.github` folder).
2. Actions → **Build Android APK** → Run workflow (≈6–8 min). Download `DiagnoSphereX-apk`.
3. Optional: push a tag like `v1.1.0` and the APK is attached to a GitHub Release automatically.

Locally: `flutter create --platforms=android --org in.diagnospherex --project-name diagnospherex .` then `flutter pub get && flutter build apk --release` (restore `lib/` and `pubspec.yaml` if `create` overwrites them).

## What changed
- `lib/liquid.dart`: the glass engine — Impeller refraction with a non-Impeller blur fallback, superellipse corners, specular edge highlight lit by device tilt, inner lens glow, spring press physics, pointer-following highlight.
- `shaders/clear_lens.frag`: subtly bends the live backdrop at the glass edge without RGB separation or duplicated-looking text.
- Settings → **Theme**: Light (default), Dark, or System. Theme changes apply immediately.
- Floating **LiquidTabBar** with a draggable puck (icons recolour inside it), glass top bar, glass sidebar (tablet), glass avatar menu.
- **LiquidToggle**, **LiquidSlider**, **LiquidSegmented** (sliding puck), glass buttons/chips/pills/progress, glass dialogs, bottom sheets, toasts, text fields.
- Settings → **Liquid Glass**: effects on/off (battery saver), tilt highlight, glass intensity.
- Page/route transitions slide instead of fade (a fade layer would blank the glass blur).
- Edge-to-edge system bars; repaint boundaries so the drifting background doesn't repaint the UI.

Authentication, document uploads, and report analysis remain demo-only because this project has no configured backend or Google/Apple identity providers. The authentication screen warns users not to enter real credentials; its demo action only opens local sample data. No provider buttons are shown until real integrations are configured.

Glass tokens come from Convx's `GlassTintTokens` (dark: white @15%, light: #F5F5F7 @40%, saturation 1.7/1.5). Convx is GPL-3.0 and Kyant0/backdrop is Apache-2.0 — check the licence implications before distributing.
