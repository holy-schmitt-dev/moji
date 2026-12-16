//
//  EmojiText.swift
//  Moji
//

enum EmojiText {
    /// Keeps the characters that are real emoji, up to `max` of them.
    static func truncate(_ text: String, max: Int) -> String {
        var emojis: [Character] = []
        for char in text where isEmoji(char) {
            emojis.append(char)
            if emojis.count >= max {
                break
            }
        }
        return String(emojis)
    }

    /// True for a character that shows as an emoji: one with emoji
    /// presentation, an emoji followed by U+FE0F, a skin tone sequence, a flag,
    /// a ZWJ sequence or a keycap sequence ending in U+20E3. Bare digits, `#`
    /// and `*` are rejected even though Unicode lists them as emoji (keycap bases).
    static func isEmoji(_ char: Character) -> Bool {
        let scalars = Array(char.unicodeScalars)
        guard let first = scalars.first else { return false }

        if scalars.last == keycap {
            return scalars.count > 1 && keycapBases.contains(first)
        }
        if first.isASCII || !first.properties.isEmoji {
            return false
        }
        if regionalIndicators.contains(first.value) {
            // A flag is two regional indicators; one alone is not an emoji.
            return scalars.count == 2 && regionalIndicators.contains(scalars[1].value)
        }
        if first.properties.isEmojiPresentation {
            return true
        }
        // Text-style emoji (like ❤ or ☝) count only when made to show as emoji.
        return scalars.contains(variationSelector16)
            || (first.properties.isEmojiModifierBase && scalars.dropFirst().contains { $0.properties.isEmojiModifier })
    }

    /// Adds `emojis` to `text` by `mode`. Spaces or newlines at the edge of the
    /// text stay where they are, so no double space is added. An empty `emojis`
    /// returns `text` as it was.
    static func compose(text: String, emojis: String, mode: InsertionMode) -> String {
        guard !emojis.isEmpty else { return text }

        switch mode {
        case .replace:
            return emojis
        case .append:
            let trailing = text.reversed().prefix(while: \.isWhitespace).count
            let body = text.dropLast(trailing)
            let separator = body.isEmpty ? "" : " "
            return String(body) + separator + emojis + String(text.suffix(trailing))
        case .prepend:
            let leading = text.prefix(while: \.isWhitespace)
            let body = text.dropFirst(leading.count)
            let separator = body.isEmpty ? "" : " "
            return String(leading) + emojis + separator + String(body)
        }
    }

    private static let keycap: Unicode.Scalar = "\u{20E3}"
    private static let variationSelector16: Unicode.Scalar = "\u{FE0F}"
    private static let keycapBases = Set("0123456789#*".unicodeScalars)
    private static let regionalIndicators: ClosedRange<UInt32> = 0x1F1E6...0x1F1FF
}
