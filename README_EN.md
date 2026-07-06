# AppHotkeyTool

[简体中文](README.md) | English

> A lightweight macOS menu-bar utility for launching, focusing, or hiding apps with global hotkeys.

## Overview

AppHotkeyTool is a native macOS utility designed to replace fragile Karabiner / Raycast / shell-script app-toggle chains. It lives in the menu bar, does not occupy the Dock, listens for global shortcuts with `CGEventTap`, and controls apps directly through `NSWorkspace` and `NSRunningApplication`.

The default mapping toggles Ghostty with `PageDown`, and more app mappings can be configured from the Chinese settings UI.

## Features

- Menu-bar utility with no Dock presence
- Keeps listening after the settings window is closed
- Add, delete, enable, or disable app hotkeys
- Choose installed `.app` bundles and resolve Bundle IDs
- Record global shortcuts, including bare function/navigation keys such as PageDown
- Actions: toggle, activate, launch, hide
- Advanced debounce and event-consumption options
- Local JSON configuration
- Login item toggle
- Packaged app icon resources

## Screenshots

![AppHotkeyTool settings preview](docs/screenshots/hero.png)

## Requirements

- macOS 14 or later
- Xcode 26 / Swift 6 toolchain for development builds
- Accessibility permission for global shortcut listening

## Install

Download the latest release from GitHub:

[Download AppHotkeyTool-v0.1.0-macos-arm64.zip](https://github.com/prozacLaputa/AppHotkeyTool/releases/download/v0.1.0/AppHotkeyTool-v0.1.0-macos-arm64.zip)

Unzip it, drag `快捷启动.app` into Applications, and open it. Then grant Accessibility permission in:

```text
System Settings -> Privacy & Security -> Accessibility
```

Add and enable the packaged `快捷启动.app`.

## Usage

After launch, a keyboard icon appears in the menu bar. Use it to:

- open settings
- reload configuration
- quit the app

Basic setup flow:

1. Click the menu-bar icon and choose “打开快捷启动”.
2. Click “添加 App”.
3. Pick an `.app`.
4. Record a shortcut.
5. Choose an action: toggle, activate, launch, or hide.
6. Click “保存”.

Default config path:

```text
~/Library/Application Support/AppHotkeyTool/config.json
```

## Keyboard Shortcuts

| Default shortcut | Action | Target |
| --- | --- | --- |
| PageDown | Toggle | Ghostty |

Letters, numbers, and regular symbol keys should use Command / Option / Control / Shift modifiers. Function and navigation keys may be used bare.

## Development

```sh
swift build
swift test
swift run AppHotkeyTool
scripts/package_app.sh
```

Notes:

- `dist/`, `.build/`, and `.swiftpm/` are build artifacts and are not published.
- The package script compiles `Assets.xcassets` to produce `Assets.car` and app icon resources.
- This is not a full Karabiner replacement. It does not remap HID devices or synthesize virtual keyboard events.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

MIT License.
