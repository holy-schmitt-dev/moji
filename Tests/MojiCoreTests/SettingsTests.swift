import Foundation
import Testing
@testable import MojiCore

struct SettingsTests {
    @Test func unsetDefaults() {
        withTemporaryDefaults { defaults in
            let settings = MojiSettings(defaults: defaults)
            #expect(settings.emojiStyle == .literal)
            #expect(settings.insertionMode == .append)
            #expect(settings.maxEmojis == .one)
        }
    }

    @Test func storedZeroMaxEmojisIsAuto() {
        withTemporaryDefaults { defaults in
            defaults.set(0, forKey: MojiSettings.Key.maxEmojis)
            #expect(MojiSettings(defaults: defaults).maxEmojis == .auto)
        }
    }

    @Test func storedValuesAreRead() {
        withTemporaryDefaults { defaults in
            defaults.set("Chaotic", forKey: MojiSettings.Key.emojiStyle)
            defaults.set("Replace", forKey: MojiSettings.Key.insertionMode)
            defaults.set(3, forKey: MojiSettings.Key.maxEmojis)
            let settings = MojiSettings(defaults: defaults)
            #expect(settings.emojiStyle == .chaotic)
            #expect(settings.insertionMode == .replace)
            #expect(settings.maxEmojis == .three)
        }
    }

    @Test func unknownStoredValuesFallBackToDefaults() {
        withTemporaryDefaults { defaults in
            defaults.set("Bogus", forKey: MojiSettings.Key.emojiStyle)
            defaults.set("Bogus", forKey: MojiSettings.Key.insertionMode)
            defaults.set(9, forKey: MojiSettings.Key.maxEmojis)
            let settings = MojiSettings(defaults: defaults)
            #expect(settings.emojiStyle == .literal)
            #expect(settings.insertionMode == .append)
            #expect(settings.maxEmojis == .one)
        }
    }
}
