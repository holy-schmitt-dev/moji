//
//  TextProcessor.swift
//  Moji
//

import AppKit
import Combine

/// What the menu bar shows: whether a run is in progress, the last failure
/// and whether the on-device model can run. Held in memory only.
@MainActor
final class MojiStatus: ObservableObject {
    static let shared = MojiStatus()

    @Published private(set) var isProcessing = false
    @Published private(set) var failure: MojiFailure?
    @Published private(set) var availability: ModelAvailability = .available

    /// How long a failure message stays up when no new run replaces it.
    private let failureDisplayTime: Duration = .seconds(8)
    private var clearTask: Task<Void, Never>?

    private init() {
        refreshAvailability()
    }

    func refreshAvailability() {
        availability = LocalLLMClient.shared.availability
    }

    func runStarted() {
        isProcessing = true
    }

    func runSucceeded() {
        isProcessing = false
        clearTask?.cancel()
        failure = nil
        refreshAvailability()
    }

    /// Shows `failure` with the system alert sound, then clears it after a short delay.
    func runFailed(_ failure: MojiFailure) {
        isProcessing = false
        self.failure = failure
        refreshAvailability()
        NSSound.beep()

        clearTask?.cancel()
        clearTask = Task { [failureDisplayTime] in
            try? await Task.sleep(for: failureDisplayTime)
            guard !Task.isCancelled else { return }
            self.failure = nil
        }
    }

    /// Ends a run that had nothing to work on, without showing a message.
    func runEnded() {
        isProcessing = false
    }
}

class TextProcessor {
    static let shared = TextProcessor()

    private let maxTextLength = 500
    private var isProcessing = false

    private init() {}

    @MainActor
    func processSelectedText() async {
        // Prevent multiple simultaneous invocations
        guard !isProcessing else {
            NSSound.beep()
            return
        }

        let status = MojiStatus.shared

        // Leave the selection and clipboard alone when the model can't run.
        if case .unavailable(let reason) = LocalLLMClient.shared.availability {
            status.runFailed(.unavailable(reason))
            return
        }

        isProcessing = true
        status.runStarted()
        defer { isProcessing = false }

        // Copy the selection, add emojis, paste, then put the clipboard back.
        // A thrown failure skips the paste, so the user's text is unchanged.
        let session = ClipboardSession(
            pasteboard: SystemPasteboard(),
            keys: SystemKeyPoster(),
            modifiers: SystemModifierState(),
            clock: SystemPollClock()
        )

        do {
            let outcome = try await session.run { selectedText in
                // Truncate if too long (for LLM processing, but keep original for output)
                let textToProcess = String(selectedText.prefix(self.maxTextLength))
                return try await self.fetchEmojisAndFormat(text: textToProcess, originalText: selectedText)
            }
            if outcome == .pasted {
                status.runSucceeded()
            } else {
                // Nothing selected, or only whitespace
                status.runEnded()
                NSSound.beep()
            }
        } catch {
            status.runFailed(error as? MojiFailure ?? .modelError)
        }
    }

    private func fetchEmojisAndFormat(text: String, originalText: String) async throws -> String {
        let emojis = try await LocalLLMClient.shared.fetchEmojis(for: text)

        // Record to history (use truncated text for display)
        let displayText = text.count > 50 ? String(text.prefix(50)) + "..." : text
        HistoryManager.shared.addItem(originalText: displayText, emojis: emojis)

        return EmojiText.compose(text: originalText, emojis: emojis, mode: SettingsManager.insertionMode)
    }
}
