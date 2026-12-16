import Testing
@testable import MojiCore

struct PopoverScreenTests {
    private func screen(
        processing: Bool = false, failure: MojiFailure? = nil, availability: ModelAvailability = .available,
        hotkey: Bool = true, servicesOnly: Bool = false
    ) -> PopoverScreen {
        .resolve(isProcessing: processing, failure: failure, availability: availability,
                 hotkeyAllowed: hotkey, usesServicesOnly: servicesOnly)
    }

    @Test func readyShowsMain() {
        #expect(screen() == .main)
    }

    @Test func missingPermissionShowsFirstRunUntilSkipped() {
        #expect(screen(hotkey: false) == .message(.firstRun))
        #expect(screen(hotkey: false, servicesOnly: true) == .main)
    }

    @Test func aRunComesFirstThenFailureThenAvailability() {
        let off = ModelAvailability.unavailable(.appleIntelligenceNotEnabled)
        #expect(screen(processing: true, failure: .noEmoji, availability: off, hotkey: false) == .message(.working))
        #expect(screen(failure: .noEmoji, availability: off, hotkey: false) == .message(.noEmoji))
        #expect(screen(availability: off, hotkey: false) == .message(.intelligenceOff))
    }

    @Test func everyReasonHasItsOwnScreen() {
        #expect(PopoverMessage(reason: .deviceNotEligible) == .cannotRun)
        #expect(PopoverMessage(reason: .appleIntelligenceNotEnabled) == .intelligenceOff)
        #expect(PopoverMessage(reason: .modelNotReady) == .gettingReady)
        #expect(PopoverMessage(reason: .unknown) == .unavailable)
        #expect(PopoverMessage(failure: .unavailable(.modelNotReady)) == .gettingReady)
        #expect(PopoverMessage(failure: .timedOut) == .timedOut)
        #expect(PopoverMessage(failure: .modelError) == .modelError)
    }

    @Test(arguments: PopoverMessage.allCases)
    func headlineHasAHighlightedLine(message: PopoverMessage) {
        #expect(message.headline.indices.contains(message.highlighted))
    }

    @Test(arguments: PopoverMessage.allCases)
    func hotkeyIsOnlySuggestedWhenItWorks(message: PopoverMessage) {
        #expect(!message.detail(hotkeyAllowed: false).contains("⌥M"))
    }
}

struct PaletteTests {
    @Test func contrastMatchesKnownValues() {
        #expect(abs(PaletteColor(0xFFFFFF).contrast(with: PaletteColor(0x000000)) - 21) < 0.001)
        #expect(PaletteColor(0x62DE7C).contrast(with: PaletteColor(0x62DE7C)) == 1)
    }

    @Test(arguments: [true, false])
    func textPassesAA(isDark: Bool) {
        let p = isDark ? Palette.dark : Palette.light
        let pairs = [(p.ink, p.field), (p.soft, p.field), (p.ink, p.low), (p.lowSoft, p.low), (p.selectionInk, p.selection)]
        for (text, background) in pairs {
            #expect(text.contrast(with: background) >= 4.5)
        }
        #expect(p.handle.contrast(with: p.field) >= 3)
    }
}
