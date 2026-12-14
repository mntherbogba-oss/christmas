@echo off
setlocal
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter is not installed or is not in PATH.
  echo Install Flutter and Android Studio first. See README_AR.md
  pause
  exit /b 1
)

rem "call" is required because flutter is itself a .bat file.
call flutter doctor

call flutter create --platforms=android --org com.university .
if errorlevel 1 goto failed

rem Set the app name shown under the icon on the phone.
powershell -NoProfile -Command "$p='android\app\src\main\AndroidManifest.xml'; $q=[char]34; $t=[IO.File]::ReadAllText($p); $t=$t.Replace('android:label='+$q+'university_market'+$q, 'android:label='+$q+'&#1587;&#1608;&#1602; &#1575;&#1604;&#1580;&#1575;&#1605;&#1593;&#1577;'+$q); [IO.File]::WriteAllText($p,$t)"

call flutter pub get
if errorlevel 1 goto failed

call flutter build apk --release
if errorlevel 1 goto failed

echo.
echo APK created at: build\app\outputs\flutter-apk\app-release.apk
pause
exit /b 0

:failed
echo.
echo Build failed. Read the error above and check README_AR.md
pause
exit /b 1
