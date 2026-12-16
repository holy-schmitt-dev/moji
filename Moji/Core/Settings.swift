//
//  Settings.swift
//  Moji
//

import Foundation

enum EmojiStyle: String, CaseIterable {
    case literal = "Literal"
    case abstract = "Abstract"
    case chaotic = "Chaotic"

    var promptDescription: String {
        switch self {
        case .literal: return "a perfect visual match - the most iconic, recognizable emoji for this exact thing"
        case .abstract: return "vibes-based and metaphorical - capture the emotional energy, not the literal meaning"
        case .chaotic: return "unhinged and hilarious - weird, surprising, delightfully cursed choices that make people laugh"
        }
    }
}

enum InsertionMode: String, CaseIterable {
    case append = "Append"
    case prepend = "Prepend"
    case replace = "Replace"
}

enum MaxEmojis: Int, CaseIterable {
    case one = 1
    case two = 2
    case three = 3
    case auto = 0

    var display: String {
        switch self {
        case .one: return "1"
        case .two: return "2"
        case .three: return "3"
        case .auto: return "Auto"
        }
    }

    var isAuto: Bool {
        self == .auto
    }
}

/// Reads the user's settings with their defaults. The keys match the
/// `@AppStorage` keys in the menu bar UI.
struct MojiSettings {
    enum Key {
        static let emojiStyle = "emojiStyle"
        static let insertionMode = "insertionMode"
        static let maxEmojis = "maxEmojis"
    }

    let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    var emojiStyle: EmojiStyle {
        defaults.string(forKey: Key.emojiStyle).flatMap(EmojiStyle.init(rawValue:)) ?? .literal
    }

    var insertionMode: InsertionMode {
        defaults.string(forKey: Key.insertionMode).flatMap(InsertionMode.init(rawValue:)) ?? .append
    }

    /// Unset means 1 (what the menu shows); a stored 0 means Auto.
    var maxEmojis: MaxEmojis {
        guard let raw = defaults.object(forKey: Key.maxEmojis) as? Int else { return .one }
        return MaxEmojis(rawValue: raw) ?? .one
    }
}
