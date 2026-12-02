DiagnoSphereX - Flutter (Dart) app: one codebase for Android APK and iOS.

GET THE APK (no installs, free):
 1. Create a PRIVATE repository on github.com and upload everything in this folder,
    including the hidden .github folder.
 2. Open Actions > "Build apps" > Run workflow.
 3. After about 6-8 minutes download "DiagnoSphereX-apk" from the run page, unzip, install app-release.apk.
    (The iOS job gives an UNSIGNED build; installing on an iPhone needs a Mac, Xcode and an Apple ID.)

ON YOUR OWN COMPUTER (Flutter installed):
   flutter create --platforms=android,ios --org in.diagnospherex --project-name diagnospherex .
   flutter pub get
   flutter run                      # phone connected
   flutter build apk --release      # build/app/outputs/flutter-apk/app-release.apk
(If flutter create replaces lib/main.dart, restore ours from this zip.)
