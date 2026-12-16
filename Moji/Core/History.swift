//
//  History.swift
//  Moji
//

import Foundation

struct HistoryItem: Codable, Identifiable, Equatable {
    let id: UUID
    let originalText: String
    let emojis: String
    let timestamp: Date

    init(originalText: String, emojis: String, timestamp: Date = Date()) {
        self.id = UUID()
        self.originalText = originalText
        self.emojis = emojis
        self.timestamp = timestamp
    }
}

/// Recent conversions, kept in user defaults on this Mac.
/// Recording follows the "Save history" switch, which is on when unset.
/// Turning it off keeps existing entries until `clear()`.
struct HistoryStore {
    enum Key {
        static let items = "emojiHistory"
        static let saveHistory = "saveHistory"
    }

    static let maxItems = 20

    let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    /// The "Save history" switch, or on when nothing is stored yet.
    var isSavingEnabled: Bool {
        defaults.object(forKey: Key.saveHistory) as? Bool ?? true
    }

    var items: [HistoryItem] {
        guard let data = defaults.data(forKey: Key.items),
              let decoded = try? JSONDecoder().decode([HistoryItem].self, from: data) else { return [] }
        return decoded
    }

    /// Adds an entry at the front, dropping an identical older one and
    /// keeping the newest `maxItems`. Does nothing when saving is off.
    /// Returns the stored entries.
    @discardableResult
    func record(originalText: String, emojis: String) -> [HistoryItem] {
        guard isSavingEnabled else { return items }
        var updated = items
        updated.removeAll { $0.emojis == emojis && $0.originalText == originalText }
        updated.insert(HistoryItem(originalText: originalText, emojis: emojis), at: 0)
        updated = Array(updated.prefix(Self.maxItems))
        save(updated)
        return updated
    }

    @discardableResult
    func remove(id: UUID) -> [HistoryItem] {
        let updated = items.filter { $0.id != id }
        save(updated)
        return updated
    }

    /// Removes every stored entry.
    func clear() {
        defaults.removeObject(forKey: Key.items)
    }

    private func save(_ items: [HistoryItem]) {
        if let data = try? JSONEncoder().encode(items) {
            defaults.set(data, forKey: Key.items)
        }
    }
}
