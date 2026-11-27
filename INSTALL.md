# SCHEDtrack — Install Guide (macOS)

## Prerequisites
- **Xcode** (from Mac App Store) — required to build macOS apps
- macOS 14.0+ (Sonoma or later)

## Install Xcode (if not installed)
1. Open **App Store** → search **Xcode** → Install (large download, ~3GB)
2. After install, open Terminal and run:
   ```
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   ```

## Build & Run (on your Mac)
1. Double-click `SCHEDtrack.xcodeproj` to open in Xcode
2. Select **My Mac** as destination (top toolbar)
3. Press **⌘R** (or Product → Run) to build and launch

## Install to Applications
1. In Xcode: **Product → Archive**
2. In Organizer: **Distribute App → Copy App**
3. Or simply: after building, find `SCHEDtrack.app` in `DerivedData` and drag to `/Applications`

## Quick Build from Terminal (after Xcode installed)
```bash
xcodebuild -project SCHEDtrack.xcodeproj -scheme SCHEDtrack -configuration Release build
open ~/Library/Developer/Xcode/DerivedData/SCHEDtrack-*/Build/Products/Release/SCHEDtrack.app
```

## Create a .DMG for Distribution to Other Macs

### One-command DMG (recommended)
```bash
./create-dmg.sh
```
This builds Release, creates `SCHEDtrack-1.0.dmg` with the app + Applications shortcut. Share the `.dmg` file — recipients double-click it and drag SCHEDtrack to Applications.

### Manual DMG via Xcode
1. In Xcode: **Product → Archive**
2. Organizer → **Distribute App → Copy App** → save `SCHEDtrack.app` to Desktop
3. In Terminal:
   ```bash
   mkdir -p /tmp/SCHEDtrack-dmg && cp -R ~/Desktop/SCHEDtrack.app /tmp/SCHEDtrack-dmg/
   ln -s /Applications /tmp/SCHEDtrack-dmg/Applications
   hdiutil create -volname "SCHEDtrack" -srcfolder /tmp/SCHEDtrack-dmg -ov -format UDZO ~/Desktop/SCHEDtrack-1.0.dmg
   ```

### Manual DMG via create-dmg tool (nicer UI)
```bash
brew install create-dmg
create-dmg --volname "SCHEDtrack" --window-size 600 400 --icon-size 100 \
  --app-drop-link 450 185 --icon "SCHEDtrack.app" 150 185 \
  "SCHEDtrack-1.0.dmg" "/path/to/SCHEDtrack.app"
```

### Code Signing & Notarization (for smooth install on other Macs)
Without signing, other Macs will show "unidentified developer" — users must **right-click → Open** on first launch.

To avoid that, sign with an Apple Developer account ($99/year):
```bash
# 1. Sign the app
codesign --deep --force --verify --verbose --sign "Developer ID Application: Your Name (TEAMID)" SCHEDtrack.app

# 2. Create DMG and sign it
codesign --sign "Developer ID Application: Your Name (TEAMID)" SCHEDtrack-1.0.dmg

# 3. Notarize (required for macOS 10.15+)
xcrun notarytool submit SCHEDtrack-1.0.dmg --apple-id "your@apple.id" --team-id TEAMID --password "app-specific-password" --wait
xcrun stapler staple SCHEDtrack-1.0.dmg
```

## Features
- **Todos** — priority, due dates, completion tracking
- **Schedule** — weekly timetable with color coding
- **Gym** — workout plans by day, exercises, intensity
- **Journal** — mood-tagged entries with search

Data is stored locally via SwiftData (no cloud required).
