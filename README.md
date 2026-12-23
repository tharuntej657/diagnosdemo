# DiagnoSphereX — Liquid Glass UI redesign

A Flutter UI implementation using the supplied DiagnoSphereX source files and the existing liquid-glass rendering engine.

## Included screens
- Welcome / onboarding
- Sign in / sign up
- Responsive application shell and overview
- Report Analyzer
- Family Health Vault
- Instant Health Intelligence
- Settings and appearance controls

## Run
1. Install Flutter (Dart SDK >= 3.3.0).
2. From this folder run `flutter pub get`.
3. Run `flutter run`.

## Important integration notes
- `assets/logo.png` is a temporary neutral placeholder so the project has a valid asset path. **Replace it with the actual DiagnoSphereX logo asset before release.** Keep the filename `assets/logo.png` or update all `Image.asset` references and launcher-icon configuration.
- Report upload, OCR, AI analysis, cloud sync, authentication, and secure persistence are UI/demo flows. Connect them to the real backend before production use.
- The uploaded source batch did not include the original shader files or platform folders. The Flutter UI uses the existing glass engine's fallback rendering path if the optional shader asset is unavailable. Regenerate platform folders with `flutter create .` if required for your target device.
- The app is not a medical diagnostic device. Displayed sample data is illustrative only.
