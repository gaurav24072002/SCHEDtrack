#!/bin/bash
set -e
cd "$(dirname "$0")"

if ! xcode-select -p 2>&1 | grep -q "Xcode.app"; then
  echo "❌ Xcode not found. Install Xcode first, then run:"
  echo "   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer"
  exit 1
fi

APP_NAME="SCHEDtrack"
DMG_NAME="${APP_NAME}-1.0.dmg"
BUILD_DIR="build"
DMG_DIR="dmg"

echo "🔨 Building Release..."
xcodebuild -project SCHEDtrack.xcodeproj -scheme SCHEDtrack -configuration Release -derivedDataPath "$BUILD_DIR/DerivedData" build

APP_PATH=$(find "$BUILD_DIR/DerivedData" -name "${APP_NAME}.app" -type d | head -1)
if [ -z "$APP_PATH" ]; then
  echo "❌ .app not found after build"
  exit 1
fi
echo "✅ Built: $APP_PATH"

# Prepare dmg contents
rm -rf "$DMG_DIR" "$DMG_NAME"
mkdir -p "$DMG_DIR"
cp -R "$APP_PATH" "$DMG_DIR/"
ln -s /Applications "$DMG_DIR/Applications"

# Create DMG
echo "📦 Creating DMG..."
hdiutil create -volname "$APP_NAME" -srcfolder "$DMG_DIR" -ov -format UDZO "$DMG_NAME"

# Optional: code sign check
if codesign -dv "$APP_PATH" 2>&1 | grep -q "Signature"; then
  echo "🔏 App is code-signed"
else
  echo "⚠️  App is NOT code-signed (ad-hoc). Recipients will need to right-click → Open on first launch."
  echo "   To properly distribute, sign with Apple Developer ID and notarize:"
  echo "   codesign --deep --force --sign 'Developer ID Application: Your Name' $APP_PATH"
  echo "   xcrun notarytool submit $DMG_NAME --apple-id ... --wait"
fi

rm -rf "$DMG_DIR" "$BUILD_DIR"
echo "✅ DMG created: $(pwd)/$DMG_NAME"
echo "   Size: $(du -h "$DMG_NAME" | cut -f1)"
