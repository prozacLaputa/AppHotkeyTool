import AppHotkeyCore
import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let appState = AppState()

    private var statusItem: NSStatusItem?
    private var eventTapController: EventTapController?
    private var appSwitcher: AppSwitcher?
    private var mainWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu-bar utility: keep the listener alive without occupying the Dock.
        NSApp.setActivationPolicy(.accessory)
        NSApp.applicationIconImage = AppIconFactory.makeIcon()

        appState.applyHandler = { [weak self] configuration in
            self?.eventTapController?.update(configuration: configuration)
            self?.appState.isListening = self?.eventTapController?.isEnabled == true
        }

        configureStatusItem()
        loadConfiguration()
        appState.refreshLoginItemStatus()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showMainWindow()
        return true
    }

    // MARK: - Configuration lifecycle

    /// Loads config from disk and (re)starts the event tap. Used on launch and
    /// on explicit "Reload from Disk". Editing in the UI does not go through here.
    func loadConfiguration() {
        do {
            let store = try ConfigurationStore()
            appState.bind(store: store)
            let configuration = try store.loadOrCreateDefault()
            appState.configuration = configuration
            appState.hasUnsavedChanges = false
            appState.lastError = nil

            appSwitcher = AppSwitcher()
            eventTapController = EventTapController(configuration: configuration) { [weak self] mapping in
                Task { @MainActor in
                    self?.handle(mapping)
                }
            }

            refreshAccessibilityStatus()
            eventTapController?.start()
            appState.isListening = eventTapController?.isEnabled == true
        } catch {
            appState.lastError = error.localizedDescription
            appState.isListening = false
        }
    }

    func openAccessibilitySettings() {
        // Prompt so the app is added to the Accessibility list on first ask.
        _ = AccessibilityPermission.isTrusted(prompt: true)
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        if let url {
            NSWorkspace.shared.open(url)
        }
    }

    private func handle(_ mapping: HotkeyMapping) {
        do {
            try appSwitcher?.perform(mapping.action, for: mapping)
            appState.lastTriggeredLabel = mapping.label
            appState.lastError = nil
        } catch {
            appState.lastError = error.localizedDescription
        }
    }

    private func refreshAccessibilityStatus() {
        appState.hasAccessibilityPermission = AccessibilityPermission.isTrusted(prompt: false)
    }

    // MARK: - Windows

    private func showMainWindow() {
        let view = SettingsView(
            appState: appState,
            openAccessibilitySettings: { [weak self] in self?.openAccessibilitySettings() },
            reloadFromDisk: { [weak self] in self?.loadConfiguration() },
            refreshPermission: { [weak self] in self?.refreshAccessibilityStatus() }
        )

        if mainWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 720, height: 560),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "快捷启动"
            window.delegate = self
            window.isReleasedWhenClosed = false
            window.setFrameAutosaveName("AppHotkeyToolMainWindow")
            window.contentView = NSHostingView(rootView: view)
            mainWindow = window
        }

        mainWindow?.center()
        mainWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        return false
    }

    // MARK: - Status item

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let image = NSImage(
            systemSymbolName: "keyboard.badge.ellipsis",
            accessibilityDescription: "快捷启动"
        )
        image?.isTemplate = true
        item.button?.image = image

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "打开快捷启动", action: #selector(openMainWindow), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "重新载入配置", action: #selector(reloadFromMenu), keyEquivalent: "r"))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"))
        item.menu = menu
        statusItem = item
    }

    @objc private func openMainWindow() {
        showMainWindow()
    }

    @objc private func reloadFromMenu() {
        loadConfiguration()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
