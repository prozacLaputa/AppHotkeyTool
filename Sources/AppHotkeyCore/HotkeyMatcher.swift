import Foundation

public struct HotkeyEvent: Equatable, Sendable {
    public var keyCode: Int
    public var modifiers: Set<HotkeyModifier>
    public var timestamp: TimeInterval

    public init(keyCode: Int, modifiers: Set<HotkeyModifier>, timestamp: TimeInterval) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.timestamp = timestamp
    }
}

public final class HotkeyMatcher: @unchecked Sendable {
    private var configuration: HotkeyConfiguration
    private var lastFireTimes: [String: TimeInterval] = [:]

    public init(configuration: HotkeyConfiguration) {
        self.configuration = configuration
    }

    public func update(configuration: HotkeyConfiguration) {
        self.configuration = configuration
        lastFireTimes = lastFireTimes.filter { id, _ in
            configuration.mappings.contains { $0.id == id }
        }
    }

    public func match(event: HotkeyEvent) -> HotkeyMatch? {
        guard let mapping = configuration.mappings.first(where: { mapping in
            mapping.enabled
                && mapping.keyCode == event.keyCode
                && Set(mapping.modifiers) == event.modifiers
        }) else {
            return nil
        }

        if let lastFireTime = lastFireTimes[mapping.id],
           event.timestamp - lastFireTime < mapping.normalizedDebounceInterval {
            return HotkeyMatch(
                mapping: mapping,
                shouldPerformAction: false,
                shouldConsumeEvent: mapping.consumeEvent
            )
        }

        lastFireTimes[mapping.id] = event.timestamp
        return HotkeyMatch(
            mapping: mapping,
            shouldPerformAction: true,
            shouldConsumeEvent: mapping.consumeEvent
        )
    }
}
