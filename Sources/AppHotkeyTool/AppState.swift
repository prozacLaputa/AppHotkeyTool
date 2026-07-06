import AppHotkeyCore
import Foundation
import SwiftUI

@MainActor
final class AppState: ObservableObject {
    @Published var configuration = HotkeyConfiguration.defaultConfig
    @Published var configPath = ""
    @Published var hasAccessibilityPermission = false
    @Published var isListening = false
    @Published var startsAtLogin = false
    @Published var hasUnsavedChanges = false
    @Published var lastTriggeredLabel: String?
    @Published var lastError: String?
    @Published var statusMessage: String?

    private var store: ConfigurationStore?

    /// Called after the user saves so the running event tap picks up the new config.
    var applyHandler: ((HotkeyConfiguration) -> Void)?

    func bind(store: ConfigurationStore) {
        self.store = store
        configPath = store.fileURL.path
    }

    func refreshLoginItemStatus() {
        startsAtLogin = LoginItemController.isEnabled
    }

    func setStartsAtLogin(_ enabled: Bool) {
        do {
            try LoginItemController.setEnabled(enabled)
            startsAtLogin = LoginItemController.isEnabled
            lastError = nil
            statusMessage = enabled ? "已开启开机启动" : "已关闭开机启动"
        } catch {
            startsAtLogin = LoginItemController.isEnabled
            lastError = "开机启动设置失败：\(error.localizedDescription)"
        }
    }

    // MARK: - Editing

    /// A SwiftUI binding to a mapping identified by id, marking the state dirty on write.
    func binding(for id: String) -> Binding<HotkeyMapping>? {
        guard configuration.mappings.contains(where: { $0.id == id }) else { return nil }
        return Binding(
            get: { [weak self] in
                self?.configuration.mappings.first(where: { $0.id == id }) ?? .makeNew(id: id)
            },
            set: { [weak self] newValue in
                guard let self else { return }
                if let index = self.configuration.mappings.firstIndex(where: { $0.id == id }) {
                    self.configuration.mappings[index] = newValue
                    self.markDirty()
                }
            }
        )
    }

    func addMapping() {
        configuration.mappings.append(.makeNew())
        markDirty()
    }

    func deleteMapping(id: String) {
        configuration.mappings.removeAll { $0.id == id }
        markDirty()
    }

    func setTarget(id: String, label: String, bundleIdentifier: String?, appPath: String?) {
        guard let index = configuration.mappings.firstIndex(where: { $0.id == id }) else { return }
        configuration.mappings[index].label = label
        configuration.mappings[index].bundleIdentifier = bundleIdentifier
        configuration.mappings[index].appPath = appPath
        markDirty()
    }

    private func markDirty() {
        hasUnsavedChanges = true
        statusMessage = nil
    }

    // MARK: - Persistence

    func save() {
        guard let store else {
            lastError = "配置存储还没有准备好"
            return
        }
        do {
            try store.save(configuration)
            hasUnsavedChanges = false
            lastError = nil
            statusMessage = "已保存并生效"
            applyHandler?(configuration)
        } catch {
            lastError = error.localizedDescription
        }
    }
}
