//
//  EmojiText.swift
//  Moji
//

enum EmojiText {
    /// Keeps the characters whose first scalar is an emoji, up to `max` of them.
    static func truncate(_ text: String, max: Int) -> String {
        var emojis: [Character] = []
        for char in text {
            if char.unicodeScalars.first?.properties.isEmoji == true {
                emojis.append(char)
                if emojis.count >= max {
                    break
                }
            }
        }
        return String(emojis)
    }
}
