import Testing
@testable import MojiCore

struct EmojiTextTests {
    @Test func keepsEmojisWithinLimit() {
        #expect(EmojiText.truncate("🐕🎉", max: 3) == "🐕🎉")
        #expect(EmojiText.truncate("🐕", max: 1) == "🐕")
    }

    @Test func dropsNonEmojiText() {
        #expect(EmojiText.truncate("Here you go: 🐕 and 🎉!", max: 5) == "🐕🎉")
    }

    @Test func keepsMultiScalarEmojiWhole() {
        #expect(EmojiText.truncate("👍🏽👨‍👩‍👧", max: 2) == "👍🏽👨‍👩‍👧")
    }

    @Test func emptyInputGivesEmptyOutput() {
        #expect(EmojiText.truncate("", max: 3) == "")
        #expect(EmojiText.truncate("no emojis here", max: 3) == "")
    }

    @Test func overLimitInputIsCut() {
        #expect(EmojiText.truncate("🐕🎉🔥✨💫", max: 1) == "🐕")
        #expect(EmojiText.truncate("🐕🎉🔥✨💫", max: 3) == "🐕🎉🔥")
        #expect(EmojiText.truncate("🐕🎉🔥✨💫🦷", max: 5) == "🐕🎉🔥✨💫")
    }
}
