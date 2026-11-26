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

## Build & Run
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

## Features
- **Todos** — priority, due dates, completion tracking
- **Schedule** — weekly timetable with color coding
- **Gym** — workout plans by day, exercises, intensity
- **Journal** — mood-tagged entries with search

Data is stored locally via SwiftData (no cloud required).
