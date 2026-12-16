//
//  SettingsManager.swift
//  Moji
//

import Foundation

/// App-wide settings from the standard defaults. Logic and defaults live in MojiSettings (Moji/Core).
struct SettingsManager {
    private static var settings: MojiSettings { MojiSettings(defaults: .standard) }

    static var emojiStyle: EmojiStyle { settings.emojiStyle }

    static var insertionMode: InsertionMode { settings.insertionMode }

    static var maxEmojis: MaxEmojis { settings.maxEmojis }
}
