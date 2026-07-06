import AppHotkeyCore
import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var appState: AppState
    var openAccessibilitySettings: () -> Void
    var reloadFromDisk: () -> Void
    var refreshPermission: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            mainContent
            Divider()
            footer
        }
        .frame(minWidth: 760, minHeight: 520)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image(nsImage: AppIconFactory.makeIcon(size: 44))
                .resizable()
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text("快捷启动")
                    .font(.title2.weight(.semibold))
                Text("给常用 App 绑定全局快捷键")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            statusPills

            Button {
                appState.addMapping()
            } label: {
                Label("添加 App", systemImage: "plus")
            }
            .keyboardShortcut("n", modifiers: [.command])
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
    }

    private var statusPills: some View {
        HStack(spacing: 8) {
            StatusPill(
                title: appState.hasAccessibilityPermission ? "权限已开" : "需要权限",
                systemImage: appState.hasAccessibilityPermission ? "checkmark.circle.fill" : "exclamationmark.triangle.fill",
                color: appState.hasAccessibilityPermission ? .green : .orange
            )

            StatusPill(
                title: appState.isListening ? "监听中" : "未监听",
                systemImage: appState.isListening ? "dot.radiowaves.left.and.right" : "pause.circle",
                color: appState.isListening ? .blue : .secondary
            )
        }
    }

    private var mainContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let lastTriggeredLabel = appState.lastTriggeredLabel {
                    Label("上次触发：\(lastTriggeredLabel)", systemImage: "bolt.fill")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                if appState.configuration.mappings.isEmpty {
                    emptyState
                } else {
                    ForEach(appState.configuration.mappings.map(\.id), id: \.self) { id in
                        if let binding = appState.binding(for: id) {
                            ShortcutRow(
                                mapping: binding,
                                onPickApp: { pickApp(for: id) },
                                onDelete: { appState.deleteMapping(id: id) }
                            )
                        }
                    }
                }
            }
            .padding(22)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "keyboard.badge.plus")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(.secondary)
            Text("还没有快捷键")
                .font(.headline)
            Text("添加一个 App，然后录制一个快捷键。")
                .font(.callout)
                .foregroundStyle(.secondary)
            Button {
                appState.addMapping()
            } label: {
                Label("添加 App", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, minHeight: 260)
    }

    private var footer: some View {
        HStack(spacing: 12) {
            if let lastError = appState.lastError {
                Label(lastError, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
                    .lineLimit(1)
                    .truncationMode(.middle)
            } else if let statusMessage = appState.statusMessage {
                Label(statusMessage, systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Text(appState.hasUnsavedChanges ? "有未保存的修改" : "配置已保存")
                    .font(.callout)
                    .foregroundStyle(appState.hasUnsavedChanges ? .orange : .secondary)
            }

            Spacer()

            Toggle("开机启动", isOn: Binding(
                get: { appState.startsAtLogin },
                set: { appState.setStartsAtLogin($0) }
            ))
            .toggleStyle(.switch)
            .help("登录 macOS 后自动启动快捷监听")

            Button(action: refreshPermission) {
                Image(systemName: "arrow.clockwise")
            }
            .help("刷新权限状态")

            Button("打开权限", action: openAccessibilitySettings)

            Button("重新载入", action: reloadFromDisk)

            Button {
                appState.save()
            } label: {
                Label("保存", systemImage: "tray.and.arrow.down")
            }
            .keyboardShortcut("s", modifiers: [.command])
            .disabled(!appState.hasUnsavedChanges)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func pickApp(for id: String) {
        let panel = NSOpenPanel()
        panel.title = "选择 App"
        panel.prompt = "选择"
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        let label = url.deletingPathExtension().lastPathComponent
        let bundleIdentifier = Bundle(url: url)?.bundleIdentifier
        appState.setTarget(id: id, label: label, bundleIdentifier: bundleIdentifier, appPath: url.path)
    }
}

private struct StatusPill: View {
    var title: String
    var systemImage: String
    var color: Color

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.caption.weight(.medium))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(color.opacity(0.10), in: Capsule())
    }
}

private struct ShortcutRow: View {
    @Binding var mapping: HotkeyMapping
    var onPickApp: () -> Void
    var onDelete: () -> Void
    @State private var showsAdvanced = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                AppIconView(appPath: mapping.appPath)
                    .frame(width: 46, height: 46)

                VStack(alignment: .leading, spacing: 3) {
                    TextField("App 名称", text: $mapping.label)
                        .font(.headline.weight(.semibold))
                        .textFieldStyle(.plain)
                    Text(mapping.appPath ?? "还未选择 App")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer()

                Toggle("启用", isOn: $mapping.enabled)
                    .toggleStyle(.switch)
            }

            HStack(spacing: 12) {
                Button(action: onPickApp) {
                    Label("选择 App", systemImage: "app.badge")
                }

                ShortcutRecorderButton(mapping: $mapping)

                Picker("", selection: $mapping.action) {
                    ForEach(AppAction.allCases, id: \.self) { action in
                        Text(action.displayName).tag(action)
                    }
                }
                .labelsHidden()
                .frame(width: 150)

                Spacer()

                Button {
                    showsAdvanced.toggle()
                } label: {
                    Image(systemName: showsAdvanced ? "chevron.up" : "chevron.down")
                }
                .buttonStyle(.borderless)
                .help("高级设置")
            }

            if showsAdvanced {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("防抖")
                            .foregroundStyle(.secondary)
                        Stepper(value: $mapping.debounceMs, in: 0...2_000, step: 50) {
                            Text("\(mapping.debounceMs) ms")
                                .monospacedDigit()
                        }
                        .frame(width: 170)

                        Toggle("拦截原按键", isOn: $mapping.consumeEvent)

                        Spacer()
                    }

                    Text(mapping.bundleIdentifier ?? "未读取到 Bundle ID")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .font(.callout)
            }

            HStack {
                Spacer()
                Button(role: .destructive, action: onDelete) {
                    Label("删除", systemImage: "trash")
                }
            }
        }
        .padding(16)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color(nsColor: .separatorColor).opacity(0.45))
        }
    }
}

private struct ShortcutRecorderButton: View {
    @Binding var mapping: HotkeyMapping
    @State private var isRecording = false
    @State private var monitor: Any?
    @State private var validationMessage: String?

    var body: some View {
        Button {
            isRecording ? stopRecording() : startRecording()
        } label: {
            Label(isRecording ? "按下快捷键" : mapping.shortcutDescription, systemImage: "keyboard")
                .frame(minWidth: 128)
        }
        .help(validationMessage ?? "录制快捷键")
        .onDisappear { stopRecording() }
    }

    private func startRecording() {
        validationMessage = nil
        isRecording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            handle(event)
            return nil
        }
    }

    private func handle(_ event: NSEvent) {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if event.keyCode == 53, flags.isEmpty {
            stopRecording()
            return
        }

        let modifiers = hotkeyModifiers(from: flags)
        if modifiers.isEmpty && !allowsBareKey(Int(event.keyCode)) {
            validationMessage = "字母和数字键需要配合修饰键使用。"
            return
        }

        mapping.keyCode = Int(event.keyCode)
        mapping.modifiers = modifiers
        stopRecording()
    }

    private func stopRecording() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
        isRecording = false
    }

    private func hotkeyModifiers(from flags: NSEvent.ModifierFlags) -> [HotkeyModifier] {
        var result: [HotkeyModifier] = []
        if flags.contains(.command) { result.append(.command) }
        if flags.contains(.option) { result.append(.option) }
        if flags.contains(.control) { result.append(.control) }
        if flags.contains(.shift) { result.append(.shift) }
        return result
    }

    private func allowsBareKey(_ keyCode: Int) -> Bool {
        KeyCodeCatalog.names[keyCode] != nil && ![36, 48, 49, 53].contains(keyCode)
    }
}

private struct AppIconView: View {
    var appPath: String?

    var body: some View {
        Group {
            if let appPath, FileManager.default.fileExists(atPath: appPath) {
                Image(nsImage: NSWorkspace.shared.icon(forFile: appPath))
                    .resizable()
            } else {
                Image(systemName: "app.dashed")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.secondary)
                    .padding(5)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }
}
