#!/bin/bash
set -e
cd "$(dirname "$0")"
if ! xcode-select -p | grep -q "Xcode.app"; then
  echo "❌ Xcode not found. Install Xcode from App Store first, then run:"
  echo "   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer"
  exit 1
fi
echo "🔨 Building SCHEDtrack..."
xcodebuild -project SCHEDtrack.xcodeproj -scheme SCHEDtrack -configuration Release build
APP=$(find ~/Library/Developer/Xcode/DerivedData -name "SCHEDtrack.app" -type d 2>/dev/null | head -1)
if [ -n "$APP" ]; then
  echo "✅ Built: $APP"
  echo "📲 Installing to /Applications..."
  rm -rf /Applications/SCHEDtrack.app
  cp -R "$APP" /Applications/SCHEDtrack.app
  echo "✅ Installed to /Applications/SCHEDtrack.app"
  open /Applications/SCHEDtrack.app
else
  echo "⚠️ Build succeeded but .app not found in DerivedData"
fi
