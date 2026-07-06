import AppHotkeyCore
import AppKit
import CoreGraphics
import Foundation

final class EventTapController {
    private let matcher: HotkeyMatcher
    private let actionHandler: @MainActor (HotkeyMapping) -> Void
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    var isEnabled: Bool {
        guard let eventTap else {
            return false
        }

        return CGEvent.tapIsEnabled(tap: eventTap)
    }

    init(
        configuration: HotkeyConfiguration,
        actionHandler: @escaping @MainActor (HotkeyMapping) -> Void
    ) {
        matcher = HotkeyMatcher(configuration: configuration)
        self.actionHandler = actionHandler
    }

    deinit {
        stop()
    }

    /// Swap in a new configuration without tearing down the tap, so the
    /// Accessibility permission and tap registration survive config edits.
    func update(configuration: HotkeyConfiguration) {
        matcher.update(configuration: configuration)
    }

    func start() {
        stop()

        let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
        let opaqueSelf = Unmanaged.passUnretained(self).toOpaque()

        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: eventTapCallback,
            userInfo: opaqueSelf
        )

        guard let eventTap else {
            return
        }

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }

        CGEvent.tapEnable(tap: eventTap, enable: true)
    }

    func stop() {
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
        }

        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }

        runLoopSource = nil
        eventTap = nil
    }

    fileprivate func handle(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let eventTap {
                CGEvent.tapEnable(tap: eventTap, enable: true)
            }

            return Unmanaged.passUnretained(event)
        }

        guard type == .keyDown else {
            return Unmanaged.passUnretained(event)
        }

        let keyCode = Int(event.getIntegerValueField(.keyboardEventKeycode))
        let hotkeyEvent = HotkeyEvent(
            keyCode: keyCode,
            modifiers: event.flags.hotkeyModifiers,
            timestamp: ProcessInfo.processInfo.systemUptime
        )

        guard let match = matcher.match(event: hotkeyEvent) else {
            return Unmanaged.passUnretained(event)
        }

        if match.shouldPerformAction {
            Task { @MainActor [actionHandler] in
                actionHandler(match.mapping)
            }
        }

        if match.shouldConsumeEvent {
            return nil
        }

        return Unmanaged.passUnretained(event)
    }
}

private let eventTapCallback: CGEventTapCallBack = { proxy, type, event, userInfo in
    guard let userInfo else {
        return Unmanaged.passUnretained(event)
    }

    let controller = Unmanaged<EventTapController>.fromOpaque(userInfo).takeUnretainedValue()
    return controller.handle(proxy: proxy, type: type, event: event)
}

private extension CGEventFlags {
    var hotkeyModifiers: Set<HotkeyModifier> {
        var modifiers = Set<HotkeyModifier>()

        if contains(.maskCommand) {
            modifiers.insert(.command)
        }

        if contains(.maskAlternate) {
            modifiers.insert(.option)
        }

        if contains(.maskControl) {
            modifiers.insert(.control)
        }

        if contains(.maskShift) {
            modifiers.insert(.shift)
        }

        return modifiers
    }
}
