//
//  ServiceProvider.swift
//  Moji
//

import AppKit

class ServiceProvider: NSObject {
    private let maxTextLength = 500
    /// A Services handler must write its result before it returns, so the run
    /// loop is spun until the model answers or this much time has passed.
    private let timeout: TimeInterval = 10

    @objc func handleService(
        _ pboard: NSPasteboard,
        userData: String,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        guard let text = pboard.string(forType: .string) else {
            error.pointee = "Failed to read text from pasteboard" as NSString
            return
        }

        // Check for empty or whitespace-only text
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else {
            error.pointee = "No text selected" as NSString
            return
        }

        let status = MojiStatus.shared

        // Hand the text back unchanged when the model can't run.
        if case .unavailable(let reason) = LocalLLMClient.shared.availability {
            status.runFailed(.unavailable(reason))
            write(text, to: pboard)
            return
        }

        // Truncate if too long (for LLM processing)
        let textToProcess = text.count > maxTextLength ? String(text.prefix(maxTextLength)) : text
        let insertionMode = SettingsManager.insertionMode
        status.runStarted()

        // The model call runs on the main actor; spinning the run loop lets it
        // make progress while this handler waits.
        let box = ResultBox()
        let task = Task {
            do {
                box.result = .success(try await LocalLLMClient.shared.fetchEmojis(for: textToProcess))
            } catch {
                box.result = .failure(error as? MojiFailure ?? .modelError)
            }
        }

        let deadline = Date().addingTimeInterval(timeout)
        while box.result == nil && Date() < deadline {
            RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.1))
        }

        switch box.result {
        case .success(let emojis):
            // Record to history (use truncated text for display)
            let displayText = textToProcess.count > 50 ? String(textToProcess.prefix(50)) + "..." : textToProcess
            HistoryManager.shared.addItem(originalText: displayText, emojis: emojis)
            status.runSucceeded()
            write(EmojiText.compose(text: text, emojis: emojis, mode: insertionMode), to: pboard)
        case .failure(let failure):
            status.runFailed(failure)
            write(text, to: pboard)
        case nil:
            task.cancel()
            status.runFailed(.timedOut)
            write(text, to: pboard)
        }
    }

    private func write(_ string: String, to pboard: NSPasteboard) {
        pboard.clearContents()
        pboard.setString(string, forType: .string)
    }
}

private final class ResultBox {
    var result: Result<String, MojiFailure>?
}
