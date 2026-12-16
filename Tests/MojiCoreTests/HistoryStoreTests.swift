import Foundation
import Testing
@testable import MojiCore

struct HistoryStoreTests {
    @Test func savingIsOnWhenUnset() {
        withTemporaryDefaults { defaults in
            let store = HistoryStore(defaults: defaults)
            #expect(store.isSavingEnabled)
            store.record(originalText: "good dog", emojis: "🐕")
            #expect(store.items.map(\.emojis) == ["🐕"])
        }
    }

    @Test func savingOnRecords() {
        withTemporaryDefaults { defaults in
            defaults.set(true, forKey: HistoryStore.Key.saveHistory)
            let store = HistoryStore(defaults: defaults)
            store.record(originalText: "a", emojis: "🍎")
            store.record(originalText: "b", emojis: "🐝")
            #expect(store.items.map(\.originalText) == ["b", "a"])
        }
    }

    @Test func storedFalseIsHonoredAndBlocksRecording() {
        withTemporaryDefaults { defaults in
            defaults.set(false, forKey: HistoryStore.Key.saveHistory)
            let store = HistoryStore(defaults: defaults)
            #expect(!store.isSavingEnabled)
            #expect(store.record(originalText: "secret", emojis: "🤫").isEmpty)
            #expect(store.items.isEmpty)
            #expect(defaults.object(forKey: HistoryStore.Key.items) == nil)
        }
    }

    @Test func turningOffKeepsExistingEntries() {
        withTemporaryDefaults { defaults in
            let store = HistoryStore(defaults: defaults)
            store.record(originalText: "kept", emojis: "📌")
            defaults.set(false, forKey: HistoryStore.Key.saveHistory)
            store.record(originalText: "skipped", emojis: "🚫")
            #expect(store.items.map(\.originalText) == ["kept"])
        }
    }

    @Test func clearEmpties() {
        withTemporaryDefaults { defaults in
            let store = HistoryStore(defaults: defaults)
            store.record(originalText: "a", emojis: "🍎")
            store.clear()
            #expect(store.items.isEmpty)
            #expect(defaults.object(forKey: HistoryStore.Key.items) == nil)
        }
    }

    @Test func duplicatesMoveToFrontAndListIsCapped() {
        withTemporaryDefaults { defaults in
            let store = HistoryStore(defaults: defaults)
            for i in 0..<(HistoryStore.maxItems + 5) {
                store.record(originalText: "\(i)", emojis: "🔢")
            }
            store.record(originalText: "10", emojis: "🔢")
            let items = store.items
            #expect(items.count == HistoryStore.maxItems)
            #expect(items.first?.originalText == "10")
            #expect(items.filter { $0.originalText == "10" }.count == 1)
        }
    }

    @Test func removeDropsOneEntry() {
        withTemporaryDefaults { defaults in
            let store = HistoryStore(defaults: defaults)
            store.record(originalText: "a", emojis: "🍎")
            let b = store.record(originalText: "b", emojis: "🐝")[0]
            #expect(store.remove(id: b.id).map(\.originalText) == ["a"])
        }
    }
}

struct AppVersionTests {
    @Test func readsShortVersion() {
        #expect(AppVersion.label(infoDictionary: ["CFBundleShortVersionString": "1.2"]) == "v1.2")
    }

    @Test func missingOrEmptyVersionIsNil() {
        #expect(AppVersion.label(infoDictionary: nil) == nil)
        #expect(AppVersion.label(infoDictionary: [:]) == nil)
        #expect(AppVersion.label(infoDictionary: ["CFBundleShortVersionString": " "]) == nil)
    }
}
