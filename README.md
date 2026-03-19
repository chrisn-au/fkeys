# FKeys

A macOS menu bar app and widget that provides clickable media control buttons — brightness, volume, mute, play/pause, Mission Control, and more.

Built for Mac users with external keyboards (especially Windows/PC keyboards) that lack native media key support.

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue)

## Features

- **Menu bar popover** — click the keyboard icon to access all controls
- **Desktop widget** — add via Edit Widgets > search "FKeys"
- **Starts on login** automatically
- No accessibility permissions needed for volume/brightness
- Mission Control (Spaces) support

### Controls

| Button | Action |
|--------|--------|
| Bright- / Bright+ | Adjust screen brightness |
| Spaces | Open Mission Control |
| Mute | Toggle mute |
| Vol- / Vol+ | Adjust volume |
| Prev / Play / Next | Media playback controls |

## Building

Requires Xcode 15+ and macOS 14+.

### Option 1: Xcode

1. Open `FKeys.xcodeproj`
2. Set your development team in Signing & Capabilities
3. Build & Run (Cmd+R)

### Option 2: Command Line

```bash
# Generate the Xcode project (requires xcodegen)
brew install xcodegen
xcodegen generate

# Build
xcodebuild -project FKeys.xcodeproj -scheme FKeys -configuration Release build

# Install
cp -R ~/Library/Developer/Xcode/DerivedData/FKeys-*/Build/Products/Release/FKeys.app /Applications/
```

> **Note:** The widget requires the app to be signed with a valid Apple Developer identity. Set your `DEVELOPMENT_TEAM` in `project.yml` before building.

## How It Works

- **Volume** — controlled via AppleScript (no special permissions needed)
- **Brightness** — uses CoreDisplay framework
- **Media keys** — simulates HID events (requires Accessibility permission for playback controls)
- **Mission Control** — launches Mission Control.app directly
- **Widget** — sends actions to the menu bar app via `DistributedNotificationCenter`

## Bonus: Windows Keyboard Setup

If you use a Windows/PC keyboard with your Mac, install [Karabiner-Elements](https://github.com/pqrs-org/Karabiner-Elements) to map F1–F12 to native media key functions.

## License

MIT
