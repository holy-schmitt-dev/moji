//
//  SettingsScreen.swift
//  Moji
//

import SwiftUI

/// The two switches as big lines of text: selected is on, plain is off.
struct SettingsSwitches: View {
    let historyIsEmpty: Bool
    @AppStorage(HistoryStore.Key.saveHistory) private var saveHistory = true
    @State private var launchAtLogin = LaunchAtLogin.app.isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            TextSwitch(
                name: "Start at login",
                note: launchAtLogin ? "Moji opens when you log in." : "You open Moji yourself.",
                isOn: Binding(get: { launchAtLogin }, set: { launchAtLogin = LaunchAtLogin.app.setEnabled($0) })
            )
            TextSwitch(name: "Save history", note: historyNote, noteLines: 2, isOn: $saveHistory)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 26)
    }

    private var historyNote: String {
        if saveHistory { return "Keeps the last 20: the first 50 characters, the emojis and the time." }
        return historyIsEmpty
            ? "New conversions aren't saved."
            : "New conversions aren't saved. Saved ones stay until you clear them."
    }
}

/// Click to flip. Dragging right selects (on), dragging left deselects (off).
struct TextSwitch: View {
    let name: String
    let note: String
    /// Space kept for the note, so a switch doesn't move the page.
    var noteLines = 1
    @Binding var isOn: Bool
    @State private var draggedFrom: CGPoint?
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(name)
                .mojiType(42, 800, line: 56, tracking: -0.04)
                .fixedSize()
                .foregroundStyle((isOn ? palette.selectionInk : palette.ink).color)
                .padding(.horizontal, isOn ? 8 : 0)
                .background { if isOn { SelectionPlate(grips: true) } }
                .frame(height: 60)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                    guard draggedFrom != value.startLocation,
                          let new = SelectionDrag.toggle(dx: value.translation.width) else { return }
                    draggedFrom = value.startLocation
                    if new != isOn { isOn = new }
                }.onEnded { value in
                    if draggedFrom != value.startLocation { isOn.toggle() }
                    draggedFrom = nil
                })
                .modifier(KeyboardFocus(outset: 4, onKey: handleKey))
                .accessibilityRepresentation { Toggle(name, isOn: $isOn).accessibilityHint(note) }

            Text("\(state) \(note)")
                .mojiType(15)
                .foregroundStyle(palette.soft.color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: noteLines == 2 ? 41 : nil, alignment: .top)
        }
    }

    private func handleKey(_ key: KeyEquivalent) -> Bool {
        switch key {
        case .space, .return: isOn.toggle()
        case .rightArrow: if !isOn { isOn = true }
        case .leftArrow: if isOn { isOn = false }
        default: return false
        }
        return true
    }

    private var state: Text {
        Text(isOn ? "On." : "Off.")
            .font(Font(MojiFont.make(size: 15, weight: 800)))
            .foregroundStyle(palette.ink.color)
    }
}

/// How to use Moji, under the switches.
struct SettingsHelp: View {
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Select text. Press ⌥M.")
                .mojiType(26, 800, line: 30, tracking: -0.03)
                .accessibilityAddTraits(.isHeader)
            note("No hotkey? Right-click the text, then choose Services, Moji This.")
            VStack(alignment: .leading, spacing: 0) {
                Divider().overlay(palette.line.color).padding(.bottom, 14)
                note("⌥M only works with Accessibility turned on for Moji.")
                LinkButton(title: "Open System Settings") { SystemSettings.accessibility.open() }
                    .accessibilityLabel("Open Accessibility settings")
            }
            VStack(alignment: .leading, spacing: 14) {
                Divider().overlay(palette.line.color)
                note("Your text never leaves this Mac.")
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .mojiType(15)
            .foregroundStyle(palette.lowSoft.color)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Underlined text button.
struct LinkButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .mojiType(15, 600)
                .overlay(alignment: .bottom) { Rectangle().frame(height: 2) }
                .frame(height: 44)
        }
        .buttonStyle(MojiButtonStyle())
    }
}

enum SystemSettings: String {
    case accessibility = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    case appleIntelligence = "x-apple.systempreferences:com.apple.Siri-Settings.extension"

    func open() {
        if let url = URL(string: rawValue) { NSWorkspace.shared.open(url) }
    }
}
