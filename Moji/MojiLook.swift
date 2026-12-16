//
//  MojiLook.swift
//  Moji
//
//  Colors, type and the shared pieces of the menu: the selection plate with
//  its drag handles, the face, and the button style.
//

import SwiftUI

extension PaletteColor {
    var color: Color { Color(.sRGB, red: red, green: green, blue: blue) }
}

extension EnvironmentValues {
    @Entry var palette = Palette.light
}

// MARK: - Type

/// Bricolage Grotesque, bundled in Moji/Fonts (SIL Open Font License).
enum MojiFont {
    private static let descriptor: CTFontDescriptor? = {
        guard let url = Bundle.main.url(forResource: "BricolageGrotesque-Variable", withExtension: "ttf"),
              let all = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor]
        else { return nil }
        return all.first
    }()

    static func make(size: CGFloat, weight: CGFloat) -> CTFont {
        guard let descriptor else {
            return NSFont.systemFont(ofSize: size, weight: weight >= 700 ? .heavy : .semibold) as CTFont
        }
        // Axis tags: wght and opsz (optical size follows the point size).
        let variation = [0x7767_6874: weight, 0x6F70_737A: min(max(size, 12), 96)] as CFDictionary
        let varied = CTFontDescriptorCreateCopyWithAttributes(
            descriptor, [kCTFontVariationAttribute: variation] as CFDictionary)
        return CTFontCreateWithFontDescriptor(varied, size, nil)
    }
}

private struct MojiType: ViewModifier {
    let size, weight, line, tracking: CGFloat

    func body(content: Content) -> some View {
        let font = MojiFont.make(size: size, weight: weight)
        let gap = line - (CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font))
        content
            .font(Font(font))
            .tracking(size * tracking)
            .lineSpacing(max(gap, 0))
            .padding(.vertical, gap / 2)
    }
}

extension View {
    /// `line` is the line height and `tracking` a share of the size.
    func mojiType(_ size: CGFloat, _ weight: CGFloat = 500, line: CGFloat = 20, tracking: CGFloat = 0) -> some View {
        modifier(MojiType(size: size, weight: weight, line: line, tracking: tracking))
    }
}

// MARK: - Selection

/// The flat block behind selected text. `grips` adds the two drag handles.
struct SelectionPlate: View {
    var grips = false
    var blinks = false
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Rectangle()
            .fill(palette.selection.color)
            .overlay(alignment: .leading) {
                if grips { Grip(dotAtTop: true).offset(x: -5) }
            }
            .overlay(alignment: .trailing) {
                if grips {
                    if blinks && !reduceMotion {
                        TimelineView(.periodic(from: .now, by: 0.5)) { context in
                            Grip(dotAtTop: false)
                                .opacity(Int(context.date.timeIntervalSinceReferenceDate * 2).isMultiple(of: 2) ? 1 : 0)
                        }
                        .offset(x: 5)
                    } else {
                        Grip(dotAtTop: false).offset(x: 5)
                    }
                }
            }
            .accessibilityHidden(true)
    }
}

/// A 3-point line as tall as the selection, with a dot past one end.
private struct Grip: View {
    let dotAtTop: Bool
    @Environment(\.palette) private var palette

    var body: some View {
        Rectangle()
            .frame(width: 3)
            .overlay(alignment: dotAtTop ? .top : .bottom) {
                Circle().frame(width: 10, height: 10).offset(y: dotAtTop ? -7 : 7)
            }
            .frame(width: 10)
            .foregroundStyle(palette.handle.color)
    }
}

// MARK: - Face

/// Two text cursors for eyes, drawn in a 24-point box.
struct MojiFace: Shape {
    let face: PopoverMessage.Face

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for x in [8.0, 16] {
            path.move(to: CGPoint(x: x, y: 4))
            path.addLine(to: CGPoint(x: x, y: 11))
        }
        switch face {
        case .ready:
            path.move(to: CGPoint(x: 4.5, y: 15.5))
            path.addCurve(to: CGPoint(x: 12, y: 20), control1: CGPoint(x: 6.5, y: 18.5), control2: CGPoint(x: 9.1, y: 20))
            path.addCurve(to: CGPoint(x: 19.5, y: 15.5), control1: CGPoint(x: 14.9, y: 20), control2: CGPoint(x: 17.5, y: 18.5))
        case .adding:
            path.move(to: CGPoint(x: 12, y: 17))
            path.addLine(to: CGPoint(x: 12, y: 19))
        case .flat:
            path.move(to: CGPoint(x: 6, y: 18))
            path.addLine(to: CGPoint(x: 18, y: 18))
        }
        return path.applying(CGAffineTransform(scaleX: rect.width / 24, y: rect.height / 24))
    }

    /// A template image for the menu bar.
    static func menuBarImage(_ face: PopoverMessage.Face) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.addPath(MojiFace(face: face).path(in: rect).cgPath)
            context.setLineWidth(2.6 * 18 / 24)
            context.setLineCap(.round)
            context.strokePath()
            return true
        }
        image.isTemplate = true
        return image
    }
}

// MARK: - Controls

/// Flat text button with a focus ring in the ink color.
struct MojiButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .modifier(FocusRingFromEnvironment())
    }
}

private struct FocusRingFromEnvironment: ViewModifier {
    @Environment(\.isFocused) private var isFocused

    func body(content: Content) -> some View {
        content.focusRing(isFocused)
    }
}

extension View {
    func focusRing(_ shown: Bool, outset: CGFloat = 4) -> some View {
        modifier(FocusRing(shown: shown, outset: outset))
    }
}

/// Makes a custom control reachable with Tab. The ring shows for keyboard use
/// only, not after a click or when the menu opens.
struct KeyboardFocus: ViewModifier {
    let outset: CGFloat
    /// Returns true when the key did something.
    let onKey: (KeyEquivalent) -> Bool
    @FocusState private var isFocused: Bool
    @State private var usesKeyboard = false

    func body(content: Content) -> some View {
        content
            .focusable(interactions: .edit)
            .focused($isFocused)
            .focusRing(isFocused && usesKeyboard, outset: outset)
            .onKeyPress { press in
                usesKeyboard = true
                return onKey(press.key) ? .handled : .ignored
            }
            .onChange(of: isFocused) {
                usesKeyboard = isFocused && NSApp.currentEvent?.type == .keyDown
            }
    }
}

private struct FocusRing: ViewModifier {
    let shown: Bool
    let outset: CGFloat
    @Environment(\.palette) private var palette

    func body(content: Content) -> some View {
        content
            .overlay {
                if shown {
                    Rectangle().strokeBorder(palette.ink.color, lineWidth: 3).padding(-outset - 3).allowsHitTesting(false)
                }
            }
            .focusEffectDisabled()
    }
}

/// A word that can be picked. The picked one is selected and underlined.
struct WordButton: View {
    let word: String
    let size, weight: CGFloat
    var tracking: CGFloat = 0
    let underlineY: CGFloat
    let isPicked: Bool
    let action: () -> Void
    @Environment(\.palette) private var palette

    var body: some View {
        Button(action: action) {
            label
                .foregroundStyle((isPicked ? palette.selectionInk : palette.ink).color)
                .background { if isPicked { underline } }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background { if isPicked { SelectionPlate() } }
                .frame(height: 44)
        }
        .buttonStyle(MojiButtonStyle())
        .accessibilityLabel(word)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }

    private var label: some View {
        Text(word).mojiType(size, weight, tracking: tracking).fixedSize()
    }

    /// The line breaks around letters that reach below it, like the "p" in "Replace".
    private var underline: some View {
        ZStack {
            Rectangle().fill(palette.selectionInk.color)
                .frame(height: 3)
                .frame(maxHeight: .infinity, alignment: .top)
                .offset(y: underlineY)
            ForEach([-2.0, 2], id: \.self) { x in
                label.foregroundStyle(palette.selection.color).offset(x: x)
            }
        }
        .accessibilityHidden(true)
    }
}
