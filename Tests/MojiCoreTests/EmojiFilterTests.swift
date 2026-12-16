import Testing
@testable import MojiCore

struct EmojiFilterTests {
    @Test(arguments: ["1", "#", "*", "7", "a", "©", "\u{1F1FA}"])
    func rejectsNonEmoji(_ text: String) {
        #expect(!EmojiText.isEmoji(Character(text)))
        #expect(EmojiText.truncate(text, max: 5) == "")
    }

    @Test func emptyInputGivesNothing() {
        #expect(EmojiText.truncate("", max: 5) == "")
    }

    @Test(arguments: [
        "\u{1F44D}",                                  // thumbs up
        "\u{2764}\u{FE0F}",                           // red heart with VS16
        "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}", // family ZWJ sequence
        "\u{1F1FA}\u{1F1F8}",                         // flag
        "1\u{FE0F}\u{20E3}",                          // keycap one
        "\u{1F44D}\u{1F3FD}",                         // thumbs up, medium skin tone
        "\u{261D}\u{1F3FD}",                          // text-style base with skin tone
    ])
    func acceptsRealEmoji(_ text: String) {
        #expect(EmojiText.isEmoji(Character(text)))
        #expect(EmojiText.truncate(text, max: 5) == text)
    }

    @Test func dropsDigitsAndSymbolsAroundEmoji() {
        #expect(EmojiText.truncate("1. 🐕 #2 * 🎉", max: 5) == "🐕🎉")
    }

    @Test func textStyleHeartWithoutSelectorIsDropped() {
        #expect(EmojiText.truncate("\u{2764}🔥", max: 5) == "🔥")
    }

    @Test func limitCountsOnlyAcceptedEmoji() {
        #expect(EmojiText.truncate("1 2 3 🐕🎉🔥", max: 2) == "🐕🎉")
        // Auto mode asks for up to five.
        #expect(EmojiText.truncate("🐕🎉🔥✨💫🦷", max: 5) == "🐕🎉🔥✨💫")
    }
}

struct ComposeTests {
    @Test func appendAddsOneSpace() {
        #expect(EmojiText.compose(text: "hello", emojis: "🐕", mode: .append) == "hello 🐕")
    }

    @Test func prependAddsOneSpace() {
        #expect(EmojiText.compose(text: "hello", emojis: "🐕", mode: .prepend) == "🐕 hello")
    }

    @Test func replaceReturnsOnlyEmojis() {
        #expect(EmojiText.compose(text: "hello", emojis: "🐕🎉", mode: .replace) == "🐕🎉")
    }

    @Test(arguments: [InsertionMode.append, .prepend, .replace])
    func emptyEmojisReturnOriginalText(_ mode: InsertionMode) {
        #expect(EmojiText.compose(text: "hello", emojis: "", mode: mode) == "hello")
        #expect(EmojiText.compose(text: "hello ", emojis: "", mode: mode) == "hello ")
    }

    @Test func appendDoesNotDoubleTrailingSpace() {
        #expect(EmojiText.compose(text: "hello ", emojis: "🐕", mode: .append) == "hello 🐕 ")
        #expect(EmojiText.compose(text: "hello\n", emojis: "🐕", mode: .append) == "hello 🐕\n")
    }

    @Test func prependDoesNotDoubleLeadingSpace() {
        #expect(EmojiText.compose(text: " hello", emojis: "🐕", mode: .prepend) == " 🐕 hello")
    }

    @Test func resultNeverHasDoubleSpaces() {
        for mode in InsertionMode.allCases {
            for text in ["hi", " hi", "hi ", " hi "] {
                #expect(!EmojiText.compose(text: text, emojis: "🐕", mode: mode).contains("  "))
            }
        }
    }
}

struct AvailabilityCopyTests {
    @Test func eachReasonHasItsOwnPlainMessage() {
        let reasons: [ModelAvailability.UnavailableReason] = [
            .deviceNotEligible, .appleIntelligenceNotEnabled, .modelNotReady, .unknown,
        ]
        let messages = reasons.map(\.message)
        #expect(Set(messages).count == reasons.count)
        #expect(messages.allSatisfy { !$0.isEmpty })
        #expect(ModelAvailability.unavailable(.appleIntelligenceNotEnabled).message.contains("turned off"))
        #expect(ModelAvailability.unavailable(.deviceNotEligible).message.contains("can't run"))
        #expect(ModelAvailability.unavailable(.modelNotReady).message.contains("getting ready"))
    }

    @Test func unavailableFailureUsesTheReasonMessage() {
        #expect(MojiFailure.unavailable(.modelNotReady).message == ModelAvailability.UnavailableReason.modelNotReady.message)
    }

    @Test func runFailuresSayTextWasNotChanged() {
        for failure in [MojiFailure.modelError, .noEmoji, .timedOut] {
            #expect(failure.message.contains("wasn't changed"))
        }
    }
}
