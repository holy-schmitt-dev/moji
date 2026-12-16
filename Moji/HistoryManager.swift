//
//  HistoryManager.swift
//  Moji
//

import Foundation
import Combine

/// Publishes the recent conversions for the menu. Storage and the
/// "Save history" rule live in HistoryStore (Moji/Core).
class HistoryManager: ObservableObject {
    static let shared = HistoryManager()

    @Published private(set) var items: [HistoryItem] = []

    private let store = HistoryStore(defaults: .standard)

    private init() {
        items = store.items
    }

    func addItem(originalText: String, emojis: String) {
        DispatchQueue.main.async {
            self.items = self.store.record(originalText: originalText, emojis: emojis)
        }
    }

    func removeItem(_ item: HistoryItem) {
        items = store.remove(id: item.id)
    }

    func clearHistory() {
        store.clear()
        items = []
    }

    var recents: [HistoryItem] {
        Array(items.prefix(10))
    }
}
