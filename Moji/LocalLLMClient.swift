//
//  LocalLLMClient.swift
//  Moji
//

import Foundation
import FoundationModels

enum LLMError: Error {
    case notAvailable
    case apiError(String)
}

@available(macOS 26.0, *)
class LocalLLMClient {
    static let shared = LocalLLMClient()

    private let model: SystemLanguageModel

    private init() {
        model = SystemLanguageModel.default
    }

    var isAvailable: Bool {
        model.isAvailable
    }

    func fetchEmojis(for text: String) async throws -> String {
        guard isAvailable else {
            throw LLMError.apiError("Apple AI is not available on this device")
        }

        let maxEmojisSetting = SettingsManager.maxEmojis
        let isAuto = maxEmojisSetting.isAuto
        let maxEmojis = isAuto ? 5 : maxEmojisSetting.rawValue
        let prompt = buildPrompt(for: text, style: SettingsManager.emojiStyle, maxEmojis: maxEmojis, isAuto: isAuto)
        let session = LanguageModelSession()
        let response = try await session.respond(to: prompt)

        let result = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
        return EmojiText.truncate(result, max: maxEmojis)
    }

    private func buildPrompt(for text: String, style: EmojiStyle, maxEmojis: Int, isAuto: Bool) -> String {
        let emojiCount: String
        if isAuto {
            emojiCount = "the right number of emojis (1-5) based on text length and context. Short text = 1-2 emojis, longer text = more emojis"
        } else if maxEmojis == 1 {
            emojiCount = "EXACTLY 1 emoji only"
        } else {
            emojiCount = "NO MORE than \(maxEmojis) emojis"
        }

        return """
        You are an emoji genius. Pick the perfect emoji(s) for this text.

        Style: \(style.promptDescription)

        CRITICAL: Return \(emojiCount). This is a hard limit.
        Output ONLY emoji characters, no text, no spaces.

        Text: \(text)

        Emoji:
        """
    }
}
