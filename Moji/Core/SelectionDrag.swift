//
//  SelectionDrag.swift
//  Moji
//

/// The math behind the emoji selection in the menu: its right edge sets how
/// many emojis, its place above, over or below the text sets where they go.
enum SelectionDrag {
    /// Slots from left to right.
    static let counts: [MaxEmojis] = [.one, .two, .three, .auto]
    /// Places from top to bottom.
    static let places: [InsertionMode] = [.prepend, .replace, .append]

    /// Movement below this is a click, not a move.
    static let moveThreshold = 20.0
    static let moveStep = 44.0
    static let edgeReach = 14.0
    static let toggleThreshold = 40.0

    static func slot(of count: MaxEmojis) -> Int {
        counts.firstIndex(of: count) ?? 0
    }

    /// How much of the row the selection covers, from 0.25 to 1.
    static func coverage(of count: MaxEmojis) -> Double {
        Double(slot(of: count) + 1) / Double(counts.count)
    }

    /// The count whose edge is closest to `x`.
    static func count(edgeAt x: Double, width: Double) -> MaxEmojis {
        guard width > 0 else { return .one }
        let edge = (x / width * Double(counts.count)).rounded()
        return counts[Int(min(max(edge, 1), Double(counts.count))) - 1]
    }

    /// The count under a click at `x`.
    static func count(clickedAt x: Double, width: Double) -> MaxEmojis {
        guard width > 0 else { return .one }
        let slot = (x / width * Double(counts.count)).rounded(.down)
        return counts[Int(min(max(slot, 0), Double(counts.count - 1)))]
    }

    static func isOnEdge(x: Double, count: MaxEmojis, width: Double) -> Bool {
        abs(x - coverage(of: count) * width) <= edgeReach
    }

    /// Where the emojis go after a vertical drag of `dy` (down is positive),
    /// or nil while the drag is still too short to count.
    static func place(from start: InsertionMode, dy: Double, hasMoved: Bool) -> InsertionMode? {
        guard hasMoved || abs(dy) >= moveThreshold else { return nil }
        return step(start, in: places, by: Int((dy / moveStep).rounded()))
    }

    static func step(_ count: MaxEmojis, by offset: Int) -> MaxEmojis {
        step(count, in: counts, by: offset)
    }

    static func step(_ place: InsertionMode, by offset: Int) -> InsertionMode {
        step(place, in: places, by: offset)
    }

    /// A sideways drag across a setting selects it (on) or deselects it (off).
    /// Nil while the drag is too short.
    static func toggle(dx: Double) -> Bool? {
        abs(dx) > toggleThreshold ? dx > 0 : nil
    }

    private static func step<T: Equatable>(_ value: T, in all: [T], by offset: Int) -> T {
        let index = (all.firstIndex(of: value) ?? 0) + offset
        return all[min(max(index, 0), all.count - 1)]
    }
}
