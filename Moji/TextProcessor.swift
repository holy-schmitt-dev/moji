//
//  TextProcessor.swift
//  Moji
//

import AppKit

class TextProcessor {
    static let shared = TextProcessor()

    private let maxTextLength = 500
    private var isProcessing = false

    // Callback to update menu bar icon during processing
    var onProcessingStateChanged: ((Bool) -> Void)?

    private init() {}

    @MainActor
    func processSelectedText() async {
        // Prevent multiple simultaneous invocations
        guard !isProcessing else {
            NSSound.beep()
            return
        }
        isProcessing = true
        onProcessingStateChanged?(true)

        defer {
            isProcessing = false
            onProcessingStateChanged?(false)
        }

        // Copy the selection, add emojis, paste, then put the clipboard back
        let session = ClipboardSession(
            pasteboard: SystemPasteboard(),
            keys: SystemKeyPoster(),
            modifiers: SystemModifierState(),
            clock: SystemPollClock()
        )

        let outcome = try? await session.run { selectedText in
            // Truncate if too long (for LLM processing, but keep original for output)
            let textToProcess = String(selectedText.prefix(self.maxTextLength))
            return await self.fetchEmojisAndFormat(text: textToProcess, originalText: selectedText)
        }

        // Nothing selected, only whitespace, or processing failed
        if outcome != .pasted {
            NSSound.beep()
        }
    }

    private func fetchEmojisAndFormat(text: String, originalText: String) async -> String {
        do {
            if #available(macOS 26.0, *) {
                let emojis = try await LocalLLMClient.shared.fetchEmojis(for: text)

                // Record to history (use truncated text for display)
                let displayText = text.count > 50 ? String(text.prefix(50)) + "..." : text
                await MainActor.run {
                    HistoryManager.shared.addItem(originalText: displayText, emojis: emojis)
                }

                switch SettingsManager.insertionMode {
                case .append:
                    return "\(originalText) \(emojis)"
                case .prepend:
                    return "\(emojis) \(originalText)"
                case .replace:
                    return emojis
                }
            } else {
                return "\(originalText) ✨"
            }
        } catch {
            NSSound.beep()
            return "\(originalText) ✨"
        }
    }
}
