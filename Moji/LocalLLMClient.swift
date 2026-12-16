//
//  LocalLLMClient.swift
//  Moji
//

import Foundation
import FoundationModels

@available(macOS 26.0, *)
class LocalLLMClient {
    static let shared = LocalLLMClient()

    private let model: SystemLanguageModel

    private init() {
        model = SystemLanguageModel.default
    }

    var availability: ModelAvailability {
        switch model.availability {
        case .available:
            return .available
        case .unavailable(let reason):
            switch reason {
            case .deviceNotEligible:
                return .unavailable(.deviceNotEligible)
            case .appleIntelligenceNotEnabled:
                return .unavailable(.appleIntelligenceNotEnabled)
            case .modelNotReady:
                return .unavailable(.modelNotReady)
            @unknown default:
                return .unavailable(.unknown)
            }
        }
    }

    /// Returns at least one emoji, or throws a `MojiFailure`.
    func fetchEmojis(for text: String) async throws -> String {
        if case .unavailable(let reason) = availability {
            throw MojiFailure.unavailable(reason)
        }

        let maxEmojisSetting = SettingsManager.maxEmojis
        let isAuto = maxEmojisSetting.isAuto
        let maxEmojis = isAuto ? 5 : maxEmojisSetting.rawValue
        let prompt = buildPrompt(for: text, style: SettingsManager.emojiStyle, maxEmojis: maxEmojis, isAuto: isAuto)
        let session = LanguageModelSession()

        let content: String
        do {
            content = try await session.respond(to: prompt).content
        } catch {
            // The error is not logged: it could echo the user's text.
            throw MojiFailure.modelError
        }

        let emojis = EmojiText.truncate(content, max: maxEmojis)
        guard !emojis.isEmpty else { throw MojiFailure.noEmoji }
        return emojis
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
