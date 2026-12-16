//
//  MessageScreen.swift
//  Moji
//

import SwiftUI

/// First run, a run in progress, failures and an unavailable model.
struct MessageScreen: View {
    let message: PopoverMessage
    let hotkeyAllowed: Bool
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(message.headline.enumerated()), id: \.offset) { index, line in
                    let isSelected = index == message.highlighted
                    Text(line)
                        .mojiType(42, 800, line: 48, tracking: -0.035)
                        .fixedSize()
                        .foregroundStyle((isSelected ? palette.selectionInk : palette.ink).color)
                        .padding(.horizontal, isSelected ? 8 : 0)
                        .background {
                            if isSelected {
                                SelectionPlate(grips: message == .working, blinks: message == .working)
                            }
                        }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(message.headline.joined(separator: " "))
            .accessibilityAddTraits(.isHeader)

            Text(message.detail(hotkeyAllowed: hotkeyAllowed))
                .mojiType(17, line: 24)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 24)

            if let destination {
                Button { destination.open() } label: {
                    Text("Open System Settings")
                        .mojiType(17, 600)
                        .foregroundStyle(palette.field.color)
                        .padding(.horizontal, 20)
                        .frame(height: 48)
                        .background(palette.ink.color)
                }
                .buttonStyle(MojiButtonStyle())
                .padding(.top, 20)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(EdgeInsets(top: 22, leading: 24, bottom: 20, trailing: 24))
    }

    private var destination: SystemSettings? {
        switch message {
        case .firstRun: return .accessibility
        case .intelligenceOff: return .appleIntelligence
        default: return nil
        }
    }
}
