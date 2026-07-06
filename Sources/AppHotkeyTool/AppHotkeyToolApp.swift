import AppHotkeyCore
import SwiftUI

@main
struct AppHotkeyToolApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // The main window is created and managed by AppDelegate as a plain
        // NSWindow so we control Dock/window behavior precisely. This empty
        // scene keeps the SwiftUI App lifecycle happy without a second window.
        Settings {
            EmptyView()
        }
    }
}
