//
//  ClipboardSession.swift
//  Moji
//

import Foundation

enum SyntheticKey {
    case copy
    case paste
}

/// Posts a synthetic key press. The app posts it with Command as the only
/// modifier flag, so a held Option or Shift cannot leak into the shortcut.
protocol KeyPoster {
    func postCommandKey(_ key: SyntheticKey)
}

enum ClipboardOutcome {
    case pasted
    case nothingSelected
}

/// One copy, process, paste cycle that leaves the user's clipboard as it was.
/// The clipboard contents are held in memory for the length of one run only.
struct ClipboardSession {
    let pasteboard: PasteboardAccess
    let keys: KeyPoster
    let modifiers: ModifierState
    let clock: PollClock

    var pollInterval: Duration = .milliseconds(10)
    /// How long to wait for the copy to land, and for Option to be let go.
    var timeout: Duration = .seconds(1)
    /// The pasteboard gives no signal when the target app has read a paste,
    /// so wait this long after Command+V before putting the old contents back.
    var pasteSettleDelay: Duration = .milliseconds(300)

    /// Copies the selection, passes its text to `process`, pastes the result,
    /// then restores the clipboard. The clipboard is also restored when nothing
    /// was selected and when `process` throws.
    func run(process: (String) async throws -> String) async throws -> ClipboardOutcome {
        let snapshot = PasteboardSnapshot(of: pasteboard)
        defer { snapshot.restore(to: pasteboard) }

        let release = ModifierRelease(
            modifiers: modifiers, clock: clock, interval: pollInterval, timeout: timeout
        )

        await release.waitForOptionRelease()
        keys.postCommandKey(.copy)

        // An app may clear the pasteboard and write to it in two steps, so
        // wait for the change and for text to be there. An unchanged
        // pasteboard means nothing was selected; its old text is never used.
        let copied = await poll(every: pollInterval, timeout: timeout, clock: clock) {
            pasteboard.changeCount != snapshot.changeCount && pasteboard.string != nil
        }
        guard copied,
              let selection = pasteboard.string,
              !selection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .nothingSelected
        }

        let result = try await process(selection)

        pasteboard.clear()
        pasteboard.write([[PasteboardSnapshot.plainTextType: Data(result.utf8)]])

        await release.waitForOptionRelease()
        keys.postCommandKey(.paste)
        await clock.sleep(pasteSettleDelay)
        return .pasted
    }
}
