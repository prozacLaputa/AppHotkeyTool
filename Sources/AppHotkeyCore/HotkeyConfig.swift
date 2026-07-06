import Foundation

public struct HotkeyConfiguration: Codable, Equatable, Sendable {
    public var mappings: [HotkeyMapping]

    public init(mappings: [HotkeyMapping]) {
        self.mappings = mappings
    }

    public static let defaultConfig = HotkeyConfiguration(
        mappings: [
            HotkeyMapping(
                id: "ghostty-page-down",
                label: "Ghostty",
                keyCode: 121,
                modifiers: [],
                bundleIdentifier: "com.mitchellh.ghostty",
                appPath: "/Applications/Ghostty.app",
                action: .toggle,
                debounceMs: 350,
                consumeEvent: true,
                enabled: true
            )
        ]
    )
}

public struct HotkeyMapping: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var label: String
    public var keyCode: Int
    public var modifiers: [HotkeyModifier]
    public var bundleIdentifier: String?
    public var appPath: String?
    public var action: AppAction
    public var debounceMs: Int
    public var consumeEvent: Bool
    public var enabled: Bool

    public init(
        id: String,
        label: String,
        keyCode: Int,
        modifiers: [HotkeyModifier],
        bundleIdentifier: String?,
        appPath: String?,
        action: AppAction,
        debounceMs: Int,
        consumeEvent: Bool,
        enabled: Bool
    ) {
        self.id = id
        self.label = label
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.bundleIdentifier = bundleIdentifier
        self.appPath = appPath
        self.action = action
        self.debounceMs = debounceMs
        self.consumeEvent = consumeEvent
        self.enabled = enabled
    }

    public var normalizedDebounceInterval: TimeInterval {
        TimeInterval(max(debounceMs, 0)) / 1_000
    }

    /// A fresh, disabled mapping used when the user adds a new row in the UI.
    /// It is disabled by default so an unconfigured shortcut never fires.
    public static func makeNew(id: String = UUID().uuidString) -> HotkeyMapping {
        HotkeyMapping(
            id: id,
            label: "新的快捷键",
            keyCode: 0,
            modifiers: [],
            bundleIdentifier: nil,
            appPath: nil,
            action: .toggle,
            debounceMs: 350,
            consumeEvent: true,
            enabled: false
        )
    }

    public var shortcutDescription: String {
        let mods = modifiers.map(\.symbol).joined()
        let key = KeyCodeCatalog.name(for: keyCode)
        return mods.isEmpty ? key : "\(mods)\(key)"
    }
}

public enum HotkeyModifier: String, Codable, CaseIterable, Equatable, Sendable {
    case command
    case option
    case control
    case shift

    public var symbol: String {
        switch self {
        case .command: return "⌘"
        case .option: return "⌥"
        case .control: return "⌃"
        case .shift: return "⇧"
        }
    }

    public var displayName: String {
        switch self {
        case .command: return "Command"
        case .option: return "Option"
        case .control: return "Control"
        case .shift: return "Shift"
        }
    }
}

public enum AppAction: String, Codable, CaseIterable, Equatable, Sendable {
    case toggle
    case activate
    case launch
    case hide

    public var displayName: String {
        switch self {
        case .toggle: return "切换"
        case .activate: return "激活"
        case .launch: return "启动"
        case .hide: return "隐藏"
        }
    }
}

/// Maps common macOS virtual key codes to human-readable names for the UI.
/// Only the keys that make sense as bare or modified global shortcuts are named;
/// anything else falls back to a generic label.
public enum KeyCodeCatalog {
    public static let names: [Int: String] = [
        // Navigation / editing keys that work well as bare shortcuts.
        115: "Home", 119: "End", 116: "Page Up", 121: "Page Down",
        117: "Delete", 114: "Help",
        123: "←", 124: "→", 125: "↓", 126: "↑",
        49: "Space", 36: "Return", 48: "Tab", 53: "Esc",
        // Function keys.
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
        98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12",
        105: "F13", 107: "F14", 113: "F15", 106: "F16", 64: "F17",
        79: "F18", 80: "F19", 90: "F20"
    ]

    public static func name(for keyCode: Int) -> String {
        if let name = names[keyCode] {
            return name
        }
        if keyCode == 0 {
            return "—"
        }
        return "按键 \(keyCode)"
    }
}

public struct HotkeyMatch: Equatable, Sendable {
    public var mapping: HotkeyMapping
    public var shouldPerformAction: Bool
    public var shouldConsumeEvent: Bool

    public init(mapping: HotkeyMapping, shouldPerformAction: Bool, shouldConsumeEvent: Bool) {
        self.mapping = mapping
        self.shouldPerformAction = shouldPerformAction
        self.shouldConsumeEvent = shouldConsumeEvent
    }
}
