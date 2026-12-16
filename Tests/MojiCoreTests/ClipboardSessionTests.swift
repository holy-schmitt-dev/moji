import Foundation
import Testing
@testable import MojiCore

private struct FakeError: Error {}

/// An image plus rich and plain text in one item, and a file in a second item.
private let richClipboard: [PasteboardItemData] = [
    [
        "public.png": Data([0x89, 0x50, 0x4E, 0x47]),
        "public.rtf": Data("{\\rtf1 old}".utf8),
        plainText: Data("old".utf8)
    ],
    ["public.file-url": Data("file:///tmp/example.txt".utf8)]
]

private struct Rig {
    let pasteboard = FakePasteboard(items: richClipboard)
    let keys = FakeKeyPoster()
    let modifiers = FakeModifierState()
    let clock = FakeClock()

    var session: ClipboardSession {
        ClipboardSession(pasteboard: pasteboard, keys: keys, modifiers: modifiers, clock: clock)
    }

    /// The frontmost app puts `text` on the pasteboard `polls` sleeps after Command+C.
    func selection(_ text: String, landsAfter polls: Int) {
        let (pasteboard, clock) = (pasteboard, clock)
        keys.onPost = { key in
            guard key == .copy else { return }
            let landAt = clock.sleeps.count + polls
            clock.onSleep = {
                if clock.sleeps.count == landAt { pasteboard.copy(text) }
            }
        }
    }
}

struct PasteboardSnapshotTests {
    @Test func restoresEveryItemAndType() {
        let pasteboard = FakePasteboard(items: richClipboard)
        let snapshot = PasteboardSnapshot(of: pasteboard)
        #expect(snapshot.items == richClipboard)

        pasteboard.copy("something else")
        snapshot.restore(to: pasteboard)

        #expect(pasteboard.items == richClipboard)
        #expect(pasteboard.items.count == 2)
        #expect(pasteboard.items[0].count == 3)
    }

    @Test func restoresAnEmptyPasteboardToEmpty() {
        let pasteboard = FakePasteboard()
        let snapshot = PasteboardSnapshot(of: pasteboard)
        pasteboard.copy("something else")
        snapshot.restore(to: pasteboard)
        #expect(pasteboard.items.isEmpty)
    }

    @Test func leavesAnUnchangedPasteboardAlone() {
        let pasteboard = FakePasteboard(items: richClipboard)
        PasteboardSnapshot(of: pasteboard).restore(to: pasteboard)
        #expect(pasteboard.changeCount == 0)
        #expect(pasteboard.writeCalls == 0)
    }
}

struct ClipboardSessionTests {
    @Test func copiesProcessesPastesAndRestores() async throws {
        let rig = Rig()
        rig.selection("hello", landsAfter: 3)
        var pastedText: String?
        let copyHook = rig.keys.onPost
        rig.keys.onPost = { key in
            copyHook?(key)
            if key == .paste { pastedText = rig.pasteboard.string }
        }
        var processed: [String] = []

        let outcome = try await rig.session.run { text in
            processed.append(text)
            return text + " 👋"
        }

        #expect(outcome == .pasted)
        #expect(processed == ["hello"])
        #expect(rig.keys.posted == [.copy, .paste])
        #expect(pastedText == "hello 👋")
        // Three polls for the copy, then the wait after the paste.
        #expect(rig.clock.sleeps == [
            .milliseconds(10), .milliseconds(10), .milliseconds(10), .milliseconds(300)
        ])
        #expect(rig.pasteboard.items == richClipboard)
    }

    @Test func unchangedPasteboardMeansNothingSelected() async throws {
        let rig = Rig()
        var processCalls = 0

        let outcome = try await rig.session.run { text in
            processCalls += 1
            return text
        }

        #expect(outcome == .nothingSelected)
        #expect(processCalls == 0)
        #expect(rig.keys.posted == [.copy])
        #expect(rig.clock.now == .seconds(1))
        // Not rewritten, not even with the same contents.
        #expect(rig.pasteboard.changeCount == 0)
        #expect(rig.pasteboard.writeCalls == 0)
        #expect(rig.pasteboard.items == richClipboard)
    }

    @Test func whitespaceSelectionIsNothingSelectedAndRestores() async throws {
        let rig = Rig()
        rig.selection("  \n", landsAfter: 1)
        var processCalls = 0

        let outcome = try await rig.session.run { text in
            processCalls += 1
            return text
        }

        #expect(outcome == .nothingSelected)
        #expect(processCalls == 0)
        #expect(rig.keys.posted == [.copy])
        #expect(rig.pasteboard.items == richClipboard)
    }

    @Test func copyWithoutTextIsNothingSelectedAndRestores() async throws {
        let rig = Rig()
        let pasteboard = rig.pasteboard
        rig.keys.onPost = { _ in
            pasteboard.clear()
            pasteboard.write([["public.png": Data([1, 2, 3])]])
        }

        let outcome = try await rig.session.run { $0 }

        #expect(outcome == .nothingSelected)
        #expect(rig.keys.posted == [.copy])
        #expect(rig.pasteboard.items == richClipboard)
    }

    @Test func restoresWhenProcessingThrows() async {
        let rig = Rig()
        rig.selection("hello", landsAfter: 1)

        await #expect(throws: FakeError.self) {
            try await rig.session.run { _ in throw FakeError() }
        }

        #expect(rig.keys.posted == [.copy])
        #expect(rig.pasteboard.items == richClipboard)
    }

    @Test func waitsForOptionBeforeCopy() async throws {
        let rig = Rig()
        rig.modifiers.isOptionHeld = true
        let (modifiers, clock, keys) = (rig.modifiers, rig.clock, rig.keys)
        var sleepsBeforeCopy: Int?
        clock.onSleep = {
            if clock.sleeps.count == 5 { modifiers.isOptionHeld = false }
        }
        keys.onPost = { key in
            if key == .copy { sleepsBeforeCopy = clock.sleeps.count }
        }

        _ = try await rig.session.run { $0 }

        #expect(sleepsBeforeCopy == 5)
    }
}

struct ModifierReleaseTests {
    @Test func returnsAtOnceWhenOptionIsUp() async {
        let clock = FakeClock()
        let release = ModifierRelease(modifiers: FakeModifierState(), clock: clock)
        #expect(await release.waitForOptionRelease())
        #expect(clock.sleeps.isEmpty)
    }

    @Test func waitsUntilOptionIsReleased() async {
        let modifiers = FakeModifierState()
        modifiers.isOptionHeld = true
        let clock = FakeClock()
        clock.onSleep = {
            if clock.now >= .milliseconds(200) { modifiers.isOptionHeld = false }
        }

        let released = await ModifierRelease(modifiers: modifiers, clock: clock).waitForOptionRelease()

        #expect(released)
        #expect(clock.now == .milliseconds(200))
    }

    @Test func givesUpAtTheDeadlineWhenOptionStaysHeld() async {
        let modifiers = FakeModifierState()
        modifiers.isOptionHeld = true
        let clock = FakeClock()

        let released = await ModifierRelease(modifiers: modifiers, clock: clock).waitForOptionRelease()

        #expect(released == false)
        #expect(clock.now == .seconds(1))
    }

    @Test func sessionStillRunsWhenOptionStaysHeld() async throws {
        let rig = Rig()
        rig.modifiers.isOptionHeld = true
        rig.selection("hello", landsAfter: 2)

        let outcome = try await rig.session.run { $0 + " 👋" }

        #expect(outcome == .pasted)
        #expect(rig.keys.posted == [.copy, .paste])
        #expect(rig.pasteboard.items == richClipboard)
    }
}
