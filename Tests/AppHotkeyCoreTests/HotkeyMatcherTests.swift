import AppHotkeyCore
import Testing

@Suite
struct HotkeyMatcherTests {
    @Test
    func defaultConfigMatchesPageDown() {
        let matcher = HotkeyMatcher(configuration: .defaultConfig)

        let match = matcher.match(event: HotkeyEvent(
            keyCode: 121,
            modifiers: [],
            timestamp: 1
        ))

        #expect(match?.mapping.id == "ghostty-page-down")
        #expect(match?.shouldPerformAction == true)
        #expect(match?.shouldConsumeEvent == true)
    }

    @Test
    func wrongModifierDoesNotMatch() {
        let matcher = HotkeyMatcher(configuration: .defaultConfig)

        let match = matcher.match(event: HotkeyEvent(
            keyCode: 121,
            modifiers: [.option],
            timestamp: 1
        ))

        #expect(match == nil)
    }

    @Test
    func disabledMappingDoesNotMatch() {
        var configuration = HotkeyConfiguration.defaultConfig
        configuration.mappings[0].enabled = false
        let matcher = HotkeyMatcher(configuration: configuration)

        let match = matcher.match(event: HotkeyEvent(
            keyCode: 121,
            modifiers: [],
            timestamp: 1
        ))

        #expect(match == nil)
    }

    @Test
    func debounceConsumesButDoesNotPerformAction() {
        let matcher = HotkeyMatcher(configuration: .defaultConfig)

        let first = matcher.match(event: HotkeyEvent(
            keyCode: 121,
            modifiers: [],
            timestamp: 1
        ))
        let second = matcher.match(event: HotkeyEvent(
            keyCode: 121,
            modifiers: [],
            timestamp: 1.1
        ))
        let third = matcher.match(event: HotkeyEvent(
            keyCode: 121,
            modifiers: [],
            timestamp: 1.5
        ))

        #expect(first?.shouldPerformAction == true)
        #expect(second?.shouldPerformAction == false)
        #expect(second?.shouldConsumeEvent == true)
        #expect(third?.shouldPerformAction == true)
    }
}
