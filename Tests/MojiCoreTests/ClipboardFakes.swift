import Foundation
@testable import MojiCore

let plainText = PasteboardSnapshot.plainTextType

final class FakePasteboard: PasteboardAccess {
    private(set) var changeCount = 0
    private(set) var items: [PasteboardItemData]
    private(set) var writeCalls = 0

    init(items: [PasteboardItemData] = []) {
        self.items = items
    }

    var string: String? {
        items.lazy.compactMap { $0[plainText] }.first.map { String(decoding: $0, as: UTF8.self) }
    }

    func clear() {
        changeCount += 1
        items = []
    }

    func write(_ items: [PasteboardItemData]) {
        writeCalls += 1
        self.items = items
    }

    /// What another app does on Command+C.
    func copy(_ text: String) {
        clear()
        items = [[plainText: Data(text.utf8)]]
    }
}

/// Time moves only when something sleeps.
final class FakeClock: PollClock {
    private(set) var now: Duration = .zero
    private(set) var sleeps: [Duration] = []
    var onSleep: (() -> Void)?

    func sleep(_ duration: Duration) async {
        now += duration
        sleeps.append(duration)
        onSleep?()
    }
}

final class FakeModifierState: ModifierState {
    var isOptionHeld = false
}

final class FakeKeyPoster: KeyPoster {
    private(set) var posted: [SyntheticKey] = []
    var onPost: ((SyntheticKey) -> Void)?

    func postCommandKey(_ key: SyntheticKey) {
        posted.append(key)
        onPost?(key)
    }
}
