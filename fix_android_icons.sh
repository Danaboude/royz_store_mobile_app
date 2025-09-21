#!/bin/bash

# Android Icon Fix Script
echo "🔄 Fixing Android Icon Issues..."

# Navigate to project root
cd "$(dirname "$0")"

# Clean existing Android icons
echo "🧹 Cleaning existing Android icons..."
rm -rf android/app/src/main/res/mipmap-*/ic_launcher*
rm -rf android/app/src/main/res/mipmap-*/ic_launcher_round*
rm -rf android/app/src/main/res/drawable-*/ic_launcher_foreground*

# Regenerate icons using flutter_launcher_icons
echo "🎨 Regenerating Android icons..."
flutter pub run flutter_launcher_icons:main

# Verify icons were generated
echo "✅ Verifying icon generation..."
ls -la android/app/src/main/res/mipmap-*/ic_launcher*
ls -la android/app/src/main/res/drawable-*/ic_launcher_foreground*

echo "🎉 Android icon fix complete!"
echo "📱 Please rebuild your app: flutter clean && flutter pub get && flutter run"
