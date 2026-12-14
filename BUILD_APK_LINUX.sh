#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter is not installed or is not in PATH. Read README_AR.md"
  exit 1
fi

flutter doctor || true
flutter create --platforms=android --org com.university .

# اسم التطبيق تحت الأيقونة على الهاتف
MANIFEST=android/app/src/main/AndroidManifest.xml
sed -i 's/android:label="university_market"/android:label="سوق الجامعة"/' "$MANIFEST"

flutter pub get
flutter build apk --release
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
