//
//  PasteboardSnapshot.swift
//  Moji
//

import Foundation

/// One pasteboard item: every representation as data, keyed by type identifier.
typealias PasteboardItemData = [String: Data]

/// The pasteboard. The app adapts NSPasteboard to this.
protocol PasteboardAccess {
    /// Goes up every time the pasteboard contents change.
    var changeCount: Int { get }
    /// Every item with every type it carries.
    var items: [PasteboardItemData] { get }
    /// The plain text on the pasteboard, if any.
    var string: String? { get }
    func clear()
    func write(_ items: [PasteboardItemData])
}

/// Everything on the pasteboard at one moment, held in memory only.
struct PasteboardSnapshot {
    /// Type identifier for plain text (the value of NSPasteboard.PasteboardType.string).
    static let plainTextType = "public.utf8-plain-text"

    let changeCount: Int
    let items: [PasteboardItemData]

    init(of pasteboard: PasteboardAccess) {
        changeCount = pasteboard.changeCount
        items = pasteboard.items
    }

    /// Puts the saved items back. Does nothing when the pasteboard has not
    /// changed since the snapshot, so an untouched clipboard stays untouched.
    func restore(to pasteboard: PasteboardAccess) {
        guard pasteboard.changeCount != changeCount else { return }
        pasteboard.clear()
        if !items.isEmpty {
            pasteboard.write(items)
        }
    }
}
