import Testing
@testable import MojiCore

struct SelectionDragTests {
    @Test(arguments: [
        (-50.0, MaxEmojis.one), (83, .one), (124, .one), (125, .two), (166, .two),
        (249, .three), (332, .auto), (900, .auto)
    ])
    func edgeSnapsToTheNearestCount(x: Double, expected: MaxEmojis) {
        #expect(SelectionDrag.count(edgeAt: x, width: 332) == expected)
    }

    @Test(arguments: [(-5.0, MaxEmojis.one), (82, .one), (84, .two), (200, .three), (331, .auto), (400, .auto)])
    func clickPicksTheSlotUnderIt(x: Double, expected: MaxEmojis) {
        #expect(SelectionDrag.count(clickedAt: x, width: 332) == expected)
    }

    @Test func emptyWidthIsSafe() {
        #expect(SelectionDrag.count(edgeAt: 10, width: 0) == .one)
        #expect(SelectionDrag.count(clickedAt: 10, width: 0) == .one)
    }

    @Test(arguments: SelectionDrag.counts)
    func edgeRoundTrips(count: MaxEmojis) {
        let x = SelectionDrag.coverage(of: count) * 332
        #expect(SelectionDrag.count(edgeAt: x, width: 332) == count)
        #expect(SelectionDrag.isOnEdge(x: x - 14, count: count, width: 332))
        #expect(!SelectionDrag.isOnEdge(x: x - 15, count: count, width: 332))
    }

    @Test func shortVerticalDragIsAClick() {
        #expect(SelectionDrag.place(from: .append, dy: -19, hasMoved: false) == nil)
        #expect(SelectionDrag.place(from: .append, dy: -19, hasMoved: true) == .append)
    }

    @Test(arguments: [(-30.0, InsertionMode.replace), (-90, .prepend), (-500, .prepend), (90, .append)])
    func verticalDragMovesThePlace(dy: Double, expected: InsertionMode) {
        #expect(SelectionDrag.place(from: .append, dy: dy, hasMoved: false) == expected)
    }

    @Test func stepsStopAtTheEnds() {
        #expect(SelectionDrag.step(MaxEmojis.one, by: -1) == .one)
        #expect(SelectionDrag.step(MaxEmojis.three, by: 1) == .auto)
        #expect(SelectionDrag.step(MaxEmojis.auto, by: 1) == .auto)
        #expect(SelectionDrag.step(InsertionMode.append, by: -1) == .replace)
        #expect(SelectionDrag.step(InsertionMode.prepend, by: -1) == .prepend)
    }

    @Test func everySettingCanBeReached() {
        #expect(Set(SelectionDrag.counts) == Set(MaxEmojis.allCases))
        #expect(Set(SelectionDrag.places) == Set(InsertionMode.allCases))
    }

    @Test func sidewaysDragSetsASwitch() {
        #expect(SelectionDrag.toggle(dx: 41) == true)
        #expect(SelectionDrag.toggle(dx: -41) == false)
        #expect(SelectionDrag.toggle(dx: 40) == nil)
    }

    @Test func summaryNamesCountAndPlace() {
        #expect(SelectionCopy.summary(count: .one, place: .append) == "Adds 1 emoji after your text.")
        #expect(SelectionCopy.summary(count: .two, place: .prepend) == "Adds up to 2 emojis before your text.")
        #expect(SelectionCopy.summary(count: .auto, place: .replace) == "Replaces your text with 1 to 5 emojis.")
        #expect(SelectionCopy.hint(place: .prepend).hasSuffix("Drag down to move."))
    }

    @Test(arguments: EmojiStyle.allCases)
    func samplesAreThreeRealEmojis(style: EmojiStyle) {
        let samples = SelectionCopy.samples(style)
        #expect(samples.count == 3)
        #expect(samples.allSatisfy { $0.count == 1 && $0.unicodeScalars.allSatisfy(\.properties.isEmoji) })
    }
}
