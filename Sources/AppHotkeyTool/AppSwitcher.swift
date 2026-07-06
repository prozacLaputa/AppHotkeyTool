import AppHotkeyCore
import AppKit
import Foundation

enum AppSwitcherError: LocalizedError {
    case missingTarget(String)
    case appURLNotFound(String)

    var errorDescription: String? {
        switch self {
        case .missingTarget(let label):
            return "No bundle identifier or app path is configured for \(label)."
        case .appURLNotFound(let label):
            return "Could not find an application URL for \(label)."
        }
    }
}

@MainActor
final class AppSwitcher {
    func perform(_ action: AppAction, for mapping: HotkeyMapping) throws {
        switch action {
        case .toggle:
            try toggle(mapping)
        case .activate:
            try activateOrLaunch(mapping)
        case .launch:
            try launch(mapping)
        case .hide:
            runningApplication(for: mapping)?.hide()
        }
    }

    private func toggle(_ mapping: HotkeyMapping) throws {
        if let app = runningApplication(for: mapping) {
            if app.isActive {
                app.hide()
            } else {
                app.activate(options: [.activateAllWindows])
            }
            return
        }

        try launch(mapping)
    }

    private func activateOrLaunch(_ mapping: HotkeyMapping) throws {
        if let app = runningApplication(for: mapping) {
            app.activate(options: [.activateAllWindows])
            return
        }

        try launch(mapping)
    }

    private func launch(_ mapping: HotkeyMapping) throws {
        let url = try applicationURL(for: mapping)
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        configuration.addsToRecentItems = false

        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { _, error in
            if let error {
                NSLog("AppHotkeyTool launch error for %@: %@", mapping.label, error.localizedDescription)
            }
        }
    }

    private func runningApplication(for mapping: HotkeyMapping) -> NSRunningApplication? {
        if let bundleIdentifier = mapping.bundleIdentifier, !bundleIdentifier.isEmpty {
            return NSRunningApplication.runningApplications(
                withBundleIdentifier: bundleIdentifier
            ).first
        }

        guard let appPath = mapping.appPath, !appPath.isEmpty else {
            return nil
        }

        return NSWorkspace.shared.runningApplications.first { app in
            app.bundleURL?.path == appPath
        }
    }

    private func applicationURL(for mapping: HotkeyMapping) throws -> URL {
        if let bundleIdentifier = mapping.bundleIdentifier,
           !bundleIdentifier.isEmpty,
           let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) {
            return url
        }

        if let appPath = mapping.appPath, !appPath.isEmpty {
            let url = URL(fileURLWithPath: appPath)
            if FileManager.default.fileExists(atPath: url.path) {
                return url
            }
        }

        if mapping.bundleIdentifier == nil && mapping.appPath == nil {
            throw AppSwitcherError.missingTarget(mapping.label)
        }

        throw AppSwitcherError.appURLNotFound(mapping.label)
    }
}
