@echo off
echo 🔄 Fixing Android Icon Issues...

REM Clean existing Android icons
echo 🧹 Cleaning existing Android icons...
del /q android\app\src\main\res\mipmap-*\ic_launcher*
del /q android\app\src\main\res\mipmap-*\ic_launcher_round*
del /q android\app\src\main\res\drawable-*\ic_launcher_foreground*

REM Regenerate icons using flutter_launcher_icons
echo 🎨 Regenerating Android icons...
flutter pub run flutter_launcher_icons:main

REM Verify icons were generated
echo ✅ Verifying icon generation...
dir android\app\src\main\res\mipmap-*\ic_launcher*
dir android\app\src\main\res\drawable-*\ic_launcher_foreground*

echo 🎉 Android icon fix complete!
echo 📱 Please rebuild your app: flutter clean && flutter pub get && flutter run
pause
