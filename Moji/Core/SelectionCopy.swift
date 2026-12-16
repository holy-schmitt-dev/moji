//
//  SelectionCopy.swift
//  Moji
//

/// The words around the emoji selection.
enum SelectionCopy {
    static func amount(_ count: MaxEmojis) -> String {
        switch count {
        case .one: return "1 emoji"
        case .two: return "up to 2 emojis"
        case .three: return "up to 3 emojis"
        case .auto: return "1 to 5 emojis"
        }
    }

    static func summary(count: MaxEmojis, place: InsertionMode) -> String {
        switch place {
        case .prepend: return "Adds \(amount(count)) before your text."
        case .replace: return "Replaces your text with \(amount(count))."
        case .append: return "Adds \(amount(count)) after your text."
        }
    }

    static func hint(place: InsertionMode) -> String {
        "Drag the edge for more. Drag \(place == .prepend ? "down" : "up") to move."
    }

    static func placeName(_ place: InsertionMode) -> String {
        switch place {
        case .prepend: return "Before text"
        case .replace: return "Replace text"
        case .append: return "After text"
        }
    }

    /// Example emojis for "meeting at 9". Fixed samples, not model output.
    static func samples(_ style: EmojiStyle) -> [String] {
        switch style {
        case .literal: return ["📅", "⏰", "👥"]
        case .abstract: return ["🫠", "☕", "💭"]
        case .chaotic: return ["🦷", "🪑", "🐌"]
        }
    }

    static func styleHelp(_ style: EmojiStyle) -> String {
        switch style {
        case .literal: return "Shows the thing itself: dog → 🐕"
        case .abstract: return "Goes by the mood: love → 💫"
        case .chaotic: return "Weird on purpose: meeting → 🦷"
        }
    }
}
