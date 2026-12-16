//
//  MenuBarView.swift
//  Moji
//

import SwiftUI

/// The menu: a colored top with the current screen, then recent emojis or
/// help below it.
struct MenuBarView: View {
    @StateObject private var history = HistoryManager.shared
    @ObservedObject private var status = MojiStatus.shared
    @AppStorage("usesServicesOnly") private var usesServicesOnly = false
    @State private var hotkeyAllowed = AXIsProcessTrusted()
    @State private var showsSettings = false
    @Environment(\.colorScheme) private var colorScheme

    static let size = CGSize(width: 380, height: 720)

    private var screen: PopoverScreen {
        .resolve(
            isProcessing: status.isProcessing,
            failure: status.failure,
            availability: status.availability,
            hotkeyAllowed: hotkeyAllowed,
            usesServicesOnly: usesServicesOnly
        )
    }

    var body: some View {
        MenuContent(
            screen: screen,
            showsSettings: $showsSettings,
            hotkeyAllowed: hotkeyAllowed,
            recents: Array(history.recents.prefix(5)),
            clearHistory: history.clearHistory,
            useServicesOnly: { usesServicesOnly = true }
        )
        .environment(\.palette, colorScheme == .dark ? .dark : .light)
        .frame(width: Self.size.width, height: height)
        .onAppear(perform: refresh)
        .onDisappear { showsSettings = false }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in refresh() }
        .task {
            // macOS sends no notice when Accessibility is turned on.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                if !hotkeyAllowed { hotkeyAllowed = AXIsProcessTrusted() }
            }
        }
    }

    /// Shorter than designed only when the screen is too small; the content then scrolls.
    private var height: CGFloat {
        min(Self.size.height, (NSScreen.main?.visibleFrame.height ?? .infinity) - 12)
    }

    private func refresh() {
        hotkeyAllowed = AXIsProcessTrusted()
        status.refreshAvailability()
    }
}

/// Everything in the menu, from plain values, so each state can be shown on its own.
struct MenuContent: View {
    let screen: PopoverScreen
    @Binding var showsSettings: Bool
    let hotkeyAllowed: Bool
    let recents: [HistoryItem]
    let clearHistory: () -> Void
    let useServicesOnly: () -> Void

    @State private var copiedID: UUID?
    @Environment(\.palette) private var palette

    private let versionLabel = AppVersion.label(infoDictionary: Bundle.main.infoDictionary)

    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .vertical) {
                page
                ScrollView { page }
            }
            footer
        }
        .foregroundStyle(palette.ink.color)
        .background(palette.low.color)
    }

    private var page: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                header
                top
                if !bottomFills { Spacer(minLength: 0) }
            }
            .background(palette.field.color)

            VStack(spacing: 0) {
                bottom
                if bottomFills { Spacer(minLength: 0) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.low.color)
        }
    }

    /// On the message screens the colored top takes the spare height instead.
    private var bottomFills: Bool { showsSettings || screen == .main }

    @ViewBuilder
    private var top: some View {
        if showsSettings {
            SettingsSwitches(historyIsEmpty: recents.isEmpty)
        } else if case .message(let message) = screen {
            MessageScreen(message: message, hotkeyAllowed: hotkeyAllowed)
        } else {
            MainScreen()
        }
    }

    @ViewBuilder
    private var bottom: some View {
        if showsSettings {
            SettingsHelp()
        } else if case .message(let message) = screen, message.below != .recent {
            messageHelp(message.below)
        } else {
            recentSection
        }
    }

    // MARK: - Header and footer

    private var header: some View {
        HStack(spacing: 8) {
            MojiFace(face: face)
                .stroke(style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
            Text("Moji").mojiType(17, 600).accessibilityAddTraits(.isHeader)
            Spacer()
            if let headerNote {
                Text(headerNote).mojiType(15, 600).foregroundStyle(palette.soft.color)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 18)
    }

    private var face: PopoverMessage.Face {
        if !showsSettings, case .message(let message) = screen { return message.face }
        return .ready
    }

    private var headerNote: String? {
        if showsSettings { return versionLabel }
        guard screen == .main else { return nil }
        return hotkeyAllowed ? "Ready. Press ⌥M" : "Ready in Services"
    }

    private var footer: some View {
        HStack {
            footerButton(showsSettings ? "Back" : "Settings") { showsSettings.toggle() }
            Spacer()
            footerButton("Quit") { NSApplication.shared.terminate(nil) }
                .accessibilityLabel("Quit Moji")
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 6)
        .background(palette.low.color)
    }

    private func footerButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).mojiType(15, 600).frame(height: 44)
        }
        .buttonStyle(MojiButtonStyle())
    }

    // MARK: - Recent

    @ViewBuilder
    private var recentSection: some View {
        if recents.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                heading("Nothing here yet.")
                lowNote(hotkeyAllowed
                        ? "Select text in any app and press ⌥M. Your last five show up here, ready to copy."
                        : "Right-click text in any app and choose Services, Moji This. Your last five show up here, ready to copy.")
            }
            .padding(EdgeInsets(top: 28, leading: 24, bottom: 14, trailing: 24))
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(spacing: 0) {
                HStack {
                    Text(recentTitle).mojiType(15, 600).accessibilityAddTraits(.isHeader)
                    Spacer()
                    if screen == .main {
                        Button(action: clearHistory) {
                            Text("Clear").mojiType(15).foregroundStyle(palette.lowSoft.color).frame(height: 32)
                        }
                        .buttonStyle(MojiButtonStyle())
                        .accessibilityLabel("Clear history")
                    }
                }
                .frame(height: 32)
                ForEach(recents) { recentRow($0) }
            }
            .padding(EdgeInsets(top: 10, leading: 24, bottom: 0, trailing: 24))
        }
    }

    private var recentTitle: String {
        guard let copied = recents.first(where: { $0.id == copiedID }) else { return "Recent, click to copy" }
        return "Copied \(copied.emojis)"
    }

    private func recentRow(_ item: HistoryItem) -> some View {
        Button { copy(item) } label: {
            HStack(spacing: 12) {
                Text(item.originalText)
                    .mojiType(15)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(palette.lowSoft.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(item.emojis).font(.system(size: 22)).fixedSize()
            }
            .frame(height: 44)
            .overlay(alignment: .top) { Rectangle().fill(palette.line.color).frame(height: 1) }
        }
        .buttonStyle(MojiButtonStyle())
        .accessibilityLabel("Copy \(item.emojis) for \(item.originalText)")
        .help("Copy emojis")
    }

    private func copy(_ item: HistoryItem) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(item.emojis, forType: .string)
        copiedID = item.id
        AccessibilityNotification.Announcement("Copied \(item.emojis)").post()
    }

    // MARK: - Help under a message

    private func messageHelp(_ below: PopoverMessage.Below) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if below == .steps {
                heading("Then press ⌥M.").padding(.bottom, 14)
                lowNote("Select some text first. Rather not give permission? Right-click the text and choose Services, Moji This.")
                LinkButton(title: "Use Services only", action: useServicesOnly)
            } else {
                lowNote("There's nothing to set up here. You can quit Moji and delete it.")
                    .padding(.bottom, 14)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func heading(_ text: String) -> some View {
        Text(text).mojiType(26, 800, line: 30, tracking: -0.03).accessibilityAddTraits(.isHeader)
    }

    private func lowNote(_ text: String) -> some View {
        Text(text)
            .mojiType(15)
            .foregroundStyle(palette.lowSoft.color)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    MenuBarView()
}
