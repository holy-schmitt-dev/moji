//
//  MainScreen.swift
//  Moji
//

import SwiftUI

/// The example text with its emojis selected, then style and place as words.
struct MainScreen: View {
    @AppStorage(MojiSettings.Key.emojiStyle) private var style = EmojiStyle.literal
    @AppStorage(MojiSettings.Key.insertionMode) private var place = InsertionMode.append
    @AppStorage(MojiSettings.Key.maxEmojis) private var count = MaxEmojis.one
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            EmojiSelection(count: $count, place: $place, samples: SelectionCopy.samples(style))
                .padding(.horizontal, 24)
                .padding(.top, 26)

            VStack(alignment: .leading, spacing: 0) {
                Text(SelectionCopy.summary(count: count, place: place))
                    .mojiType(17, line: 24)
                Text(SelectionCopy.hint(place: place))
                    .mojiType(15, line: 24)
                    .foregroundStyle(palette.soft.color)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)

            VStack(spacing: 0) {
                row("Emoji style", EmojiStyle.allCases) { option in
                    WordButton(word: option.rawValue, size: 22, weight: 800, tracking: -0.03, underlineY: 18.5,
                               isPicked: style == option) { style = option }
                        .help(SelectionCopy.styleHelp(option))
                }
                row("Where emojis go", SelectionDrag.places) { option in
                    WordButton(word: SelectionCopy.placeName(option), size: 17, weight: 600, underlineY: 18,
                               isPicked: place == option) { place = option }
                }
            }
            .padding(EdgeInsets(top: 14, leading: 16, bottom: 16, trailing: 16))
        }
    }

    private func row<Option: Hashable>(
        _ title: String, _ options: [Option], @ViewBuilder button: @escaping (Option) -> some View
    ) -> some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                if option != options.first { Spacer(minLength: 0) }
                button(option)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
}

/// Drag the right edge to set how many emojis; drag up or down to set where
/// they go. Clicking a slot or using the arrow keys does the same.
struct EmojiSelection: View {
    @Binding var count: MaxEmojis
    @Binding var place: InsertionMode
    let samples: [String]

    private struct Drag {
        let start: CGPoint
        let isOnEdge: Bool
        let startPlace: InsertionMode
        var hasMoved = false
    }

    @State private var drag: Drag?
    @State private var isOverEdge = false
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let width = 332.0
    private static let textHeight = 56.0
    private static let rowHeight = 84.0
    private static let gap = 14.0

    private var textY: Double { place == .prepend ? Self.rowHeight + Self.gap : 0 }
    private var rowY: Double { place == .prepend ? 0 : Self.textHeight + Self.gap }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Text("meeting at 9")
                .mojiType(54, 800, line: Self.textHeight, tracking: -0.045)
                .fixedSize()
                .overlay {
                    if place == .replace {
                        Rectangle().frame(height: 5).offset(y: 3)
                    }
                }
                .offset(y: textY)
            row.offset(y: rowY)
        }
        .frame(width: Self.width, height: Self.textHeight + Self.gap + Self.rowHeight, alignment: .topLeading)
        .contentShape(Rectangle().inset(by: -8))
        .gesture(DragGesture(minimumDistance: 0).onChanged(dragChanged).onEnded(dragEnded))
        .onContinuousHover { phase in
            if case .active(let point) = phase { isOverEdge = isEdge(point) }
        }
        .pointerStyle(isOverEdge ? .columnResize : .grabIdle)
        .modifier(KeyboardFocus(outset: 8, onKey: handleKey))
        .accessibilityElement()
        .accessibilityLabel("How many emojis")
        .accessibilityValue(SelectionCopy.summary(count: count, place: place))
        .accessibilityHint("Left and right arrows change how many. Up and down arrows change where they go.")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: setCount(SelectionDrag.step(count, by: 1))
            case .decrement: setCount(SelectionDrag.step(count, by: -1))
            @unknown default: break
            }
        }
        .accessibilityActions {
            ForEach(SelectionDrag.places, id: \.self) { option in
                Button("Put emojis: \(SelectionCopy.placeName(option))") { setPlace(option) }
            }
        }
    }

    private var row: some View {
        ZStack(alignment: .topLeading) {
            SelectionPlate(grips: true)
                .frame(width: SelectionDrag.coverage(of: count) * Self.width)
            HStack(spacing: 0) {
                ForEach(SelectionDrag.counts.indices, id: \.self) { slot($0) }
            }
        }
        .frame(width: Self.width, height: Self.rowHeight)
    }

    /// Selected slots show sample emojis; the rest show their number. Auto
    /// shows two emojis and leaves the third slot open.
    @ViewBuilder
    private func slot(_ index: Int) -> some View {
        let isInside = index <= SelectionDrag.slot(of: count)
        let option = SelectionDrag.counts[index]
        Group {
            if isInside, index < (count.isAuto ? 2 : 3) {
                Text(samples[index]).font(.system(size: 52)).fixedSize()
            } else if isInside, !option.isAuto {
                Color.clear
            } else {
                Text(option.display).mojiType(option.isAuto ? 22 : 28, 800)
            }
        }
        .foregroundStyle((isInside ? palette.selectionInk : palette.soft).color)
        .frame(width: Self.width / 4, height: Self.rowHeight)
    }

    // MARK: - Changes

    private func dragChanged(_ value: DragGesture.Value) {
        // A cancelled drag never ends, so a new start point begins a new one.
        if drag?.start != value.startLocation {
            drag = Drag(start: value.startLocation, isOnEdge: isEdge(value.startLocation), startPlace: place)
        }
        guard let drag else { return }
        if drag.isOnEdge {
            if value.translation != .zero {
                setCount(SelectionDrag.count(edgeAt: value.location.x, width: Self.width))
            }
        } else if let new = SelectionDrag.place(
            from: drag.startPlace, dy: value.translation.height, hasMoved: drag.hasMoved
        ) {
            self.drag?.hasMoved = true
            setPlace(new)
        }
    }

    private func dragEnded(_ value: DragGesture.Value) {
        if let drag, !drag.isOnEdge, !drag.hasMoved, isInRow(value.startLocation.y) {
            setCount(SelectionDrag.count(clickedAt: value.startLocation.x, width: Self.width))
        }
        drag = nil
    }

    private func isInRow(_ y: Double) -> Bool { (rowY...(rowY + Self.rowHeight)).contains(y) }

    private func isEdge(_ point: CGPoint) -> Bool {
        (rowY - 8...(rowY + Self.rowHeight + 8)).contains(point.y)
            && SelectionDrag.isOnEdge(x: point.x, count: count, width: Self.width)
    }

    private func handleKey(_ key: KeyEquivalent) -> Bool {
        switch key {
        case .leftArrow: setCount(SelectionDrag.step(count, by: -1))
        case .rightArrow: setCount(SelectionDrag.step(count, by: 1))
        case .upArrow: setPlace(SelectionDrag.step(place, by: -1))
        case .downArrow: setPlace(SelectionDrag.step(place, by: 1))
        default: return false
        }
        return true
    }

    private func setCount(_ new: MaxEmojis) {
        if new != count { withAnimation(animation) { count = new } }
    }

    private func setPlace(_ new: InsertionMode) {
        if new != place { withAnimation(animation) { place = new } }
    }

    private var animation: Animation? { reduceMotion ? nil : .snappy(duration: 0.18) }
}
