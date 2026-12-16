//
//  Palette.swift
//  Moji
//

import Foundation

struct PaletteColor: Equatable, Sendable {
    let red, green, blue: Double

    init(_ hex: UInt32) {
        red = Double(hex >> 16 & 0xFF) / 255
        green = Double(hex >> 8 & 0xFF) / 255
        blue = Double(hex & 0xFF) / 255
    }

    /// WCAG contrast ratio, from 1 to 21.
    func contrast(with other: PaletteColor) -> Double {
        let (a, b) = (luminance, other.luminance)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    private var luminance: Double {
        func linear(_ c: Double) -> Double {
            c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }
}

/// The menu's colors. `field` is the top area, `low` the bottom one.
struct Palette: Sendable {
    let field, ink, soft: PaletteColor
    let low, lowSoft, line: PaletteColor
    let selection, selectionInk, handle: PaletteColor

    static let light = Palette(
        field: .init(0x62DE7C), ink: .init(0x08301A), soft: .init(0x10462A),
        low: .init(0xF1FBF0), lowSoft: .init(0x3A6248), line: .init(0xCBE6CF),
        selection: .init(0xFFFFFF), selectionInk: .init(0x08301A), handle: .init(0x08301A)
    )

    static let dark = Palette(
        field: .init(0x0B4426), ink: .init(0xDFFAE3), soft: .init(0x9FDDB0),
        low: .init(0x051D10), lowSoft: .init(0x8DC29C), line: .init(0x17402A),
        selection: .init(0x62DE7C), selectionInk: .init(0x04200F), handle: .init(0xFFFFFF)
    )
}
