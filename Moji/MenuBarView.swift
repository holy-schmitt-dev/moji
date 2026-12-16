//
//  MenuBarView.swift
//  Moji
//

import SwiftUI

// MARK: - Custom Font Extension

extension Font {
    static func rounded(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded, weight: weight)
    }

    static func rounded(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - Theme Colors

struct MojiTheme {
    static let accent = Color.purple
    /// Icons and large text.
    static let accentGradient = LinearGradient(
        colors: [Color(red: 0.5, green: 0.3, blue: 0.9), Color(red: 0.6, green: 0.4, blue: 1.0)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    /// Fills behind white text. Both stops keep white text above 4.5:1.
    static let fillGradient = LinearGradient(
        colors: [Color(red: 0.45, green: 0.25, blue: 0.85), Color(red: 0.5, green: 0.3, blue: 0.9)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let subtleGradient = LinearGradient(
        colors: [Color.purple.opacity(0.12), Color(red: 0.5, green: 0.4, blue: 0.9).opacity(0.08)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let cardBackground = Color.primary.opacity(0.05)
    /// Secondary text that stays above 4.5:1 on the window background in light and dark mode.
    static let secondaryText = Color.primary.opacity(0.75)
}

// MARK: - Pill Toggle Button

struct PillToggle<T: Hashable>: View {
    let title: String
    let options: [(value: T, label: String)]
    @Binding var selection: T
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let isSelected = selection == option.value

                Button(action: {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.7)) {
                        selection = option.value
                    }
                }) {
                    Text(option.label)
                        .font(.rounded(size: 13, weight: isSelected ? .semibold : .medium))
                        .foregroundColor(isSelected ? .white : .primary.opacity(0.7))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            Group {
                                if isSelected {
                                    Capsule()
                                        .fill(MojiTheme.fillGradient)
                                        .shadow(color: .purple.opacity(0.3), radius: 4, y: 2)
                                } else {
                                    Capsule()
                                        .fill(Color.primary.opacity(0.08))
                                }
                            }
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(title): \(option.label)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    let icon: String
    var color: Color = .primary

    var body: some View {
        Label {
            Text(title)
                .font(.rounded(.headline, weight: .bold))
        } icon: {
            Image(systemName: icon)
                .foregroundStyle(MojiTheme.accentGradient)
                .accessibilityHidden(true)
        }
        .foregroundColor(color)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Main View

struct MenuBarView: View {
    @AppStorage("emojiStyle") private var emojiStyle = EmojiStyle.literal.rawValue
    @AppStorage("insertionMode") private var insertionMode = InsertionMode.append.rawValue
    @AppStorage("maxEmojis") private var maxEmojis = MaxEmojis.one.rawValue
    @AppStorage(HistoryStore.Key.saveHistory) private var saveHistory = true
    @State private var launchAtLogin = LaunchAtLogin.app.isEnabled
    @StateObject private var history = HistoryManager.shared
    @ObservedObject private var status = MojiStatus.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let versionLabel = AppVersion.label(infoDictionary: Bundle.main.infoDictionary)

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView

            // Model availability, progress and the last error
            statusView

            ScrollView {
                VStack(spacing: 20) {
                    // Recent History
                    if !history.recents.isEmpty {
                        historySection
                    }

                    // Settings
                    settingsSection

                    // Help
                    helpSection
                }
                .padding()
            }

            // Footer
            footerView
        }
        .frame(width: 340, height: 580)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            HStack(spacing: 10) {
                Text("✨")
                    .font(.system(size: 28))
                    .accessibilityHidden(true)
                Text("Moji")
                    .font(.rounded(size: 24, weight: .bold))
                    .foregroundStyle(MojiTheme.accentGradient)
                    .accessibilityAddTraits(.isHeader)
            }

            Spacer()

            Text("⌥M")
                .font(.rounded(size: 12, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(MojiTheme.fillGradient)
                )
                .accessibilityLabel("Hotkey: Option M")
        }
        .padding()
        .background(MojiTheme.subtleGradient)
    }

    // MARK: - Status

    private var statusView: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            statusIcon
                .accessibilityHidden(true)

            Text(statusMessage)
                .font(.rounded(size: 12, weight: .medium))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
        .onAppear { status.refreshAvailability() }
    }

    private var statusMessage: String {
        if status.isProcessing {
            return "Adding emojis…"
        }
        if let failure = status.failure {
            return failure.message
        }
        return status.availability.message
    }

    @ViewBuilder
    private var statusIcon: some View {
        if status.isProcessing {
            if reduceMotion {
                Image(systemName: "hourglass")
                    .foregroundColor(.secondary)
            } else {
                ProgressView()
                    .controlSize(.small)
            }
        } else if status.failure != nil || status.availability != .available {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
        } else {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
    }

    // MARK: - History Section

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Recent", icon: "clock.fill")
                Spacer()
                Button(action: {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3)) {
                        history.clearHistory()
                    }
                }) {
                    Text("Clear")
                        .font(.rounded(size: 12, weight: .medium))
                        .foregroundColor(MojiTheme.secondaryText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear history")
            }

            VStack(spacing: 4) {
                ForEach(history.recents.prefix(5)) { item in
                    historyRow(item: item)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(MojiTheme.cardBackground)
        )
    }

    private func historyRow(item: HistoryItem) -> some View {
        Button(action: { copyToClipboard(item.emojis) }) {
            HStack(spacing: 12) {
                Text(item.emojis)
                    .font(.system(size: 22))

                Text(item.originalText)
                    .font(.rounded(size: 13, weight: .medium))
                    .foregroundColor(MojiTheme.secondaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer()
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(0.03))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Copy \(item.emojis) for \(item.originalText)")
        .help("Copy emojis")
    }

    // MARK: - Settings Section

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Settings", icon: "slider.horizontal.3")

            // Max Emojis
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text("Max Emojis")
                        .font(.rounded(size: 13, weight: .medium))
                } icon: {
                    Text("#")
                        .font(.rounded(size: 13, weight: .bold))
                        .foregroundStyle(MojiTheme.accentGradient)
                        .accessibilityHidden(true)
                }
                .foregroundColor(MojiTheme.secondaryText)
                .accessibilityHidden(true)

                PillToggle(
                    title: "Max Emojis",
                    options: MaxEmojis.allCases.map { ($0.rawValue, $0.display) },
                    selection: $maxEmojis
                )
            }

            // Emoji Style
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text("Style")
                        .font(.rounded(size: 13, weight: .medium))
                } icon: {
                    Image(systemName: "paintbrush.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(MojiTheme.accentGradient)
                }
                .foregroundColor(MojiTheme.secondaryText)
                .accessibilityHidden(true)

                PillToggle(
                    title: "Style",
                    options: EmojiStyle.allCases.map { ($0.rawValue, $0.rawValue) },
                    selection: $emojiStyle
                )
            }

            // Insertion Mode
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text("Insert Mode")
                        .font(.rounded(size: 13, weight: .medium))
                } icon: {
                    Image(systemName: "text.insert")
                        .font(.system(size: 12))
                        .foregroundStyle(MojiTheme.accentGradient)
                }
                .foregroundColor(MojiTheme.secondaryText)
                .accessibilityHidden(true)

                PillToggle(
                    title: "Insert Mode",
                    options: InsertionMode.allCases.map { ($0.rawValue, $0.rawValue) },
                    selection: $insertionMode
                )
            }

            // Launch at Login
            Toggle(isOn: Binding(
                get: { launchAtLogin },
                set: { launchAtLogin = LaunchAtLogin.app.setEnabled($0) }
            )) {
                settingLabel("Launch at login", icon: "power.circle.fill")
            }
            .toggleStyle(.switch)
            .tint(MojiTheme.accent)

            // Save History
            VStack(alignment: .leading, spacing: 6) {
                Toggle(isOn: $saveHistory) {
                    settingLabel("Save history", icon: "clock.arrow.circlepath")
                }
                .toggleStyle(.switch)
                .tint(MojiTheme.accent)

                if !saveHistory {
                    Text(history.items.isEmpty
                         ? "New conversions aren't saved."
                         : "New conversions aren't saved. Saved ones stay until you clear them.")
                        .font(.rounded(size: 11, weight: .medium))
                        .foregroundColor(MojiTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(MojiTheme.cardBackground)
        )
    }

    private func settingLabel(_ title: String, icon: String) -> some View {
        Label {
            Text(title)
                .font(.rounded(size: 13, weight: .medium))
        } icon: {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundStyle(MojiTheme.accentGradient)
                .accessibilityHidden(true)
        }
        .foregroundColor(MojiTheme.secondaryText)
    }

    // MARK: - Help Section

    private var helpSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "How to Use", icon: "sparkles")

            // Quick Start
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 8) {
                    helpStep(number: "1", text: "Select any text in any app")
                    helpStep(number: "2", text: "Press ⌥M (Option + M)")
                    helpStep(number: "3", text: "Emojis are added automatically!")
                }
            }

            Divider()
                .background(Color.purple.opacity(0.3))

            // Alternative Method
            VStack(alignment: .leading, spacing: 6) {
                helpHeading("Alternative", icon: "cursorarrow.click.2")

                Text("Right-click → Services → Moji This")
                    .font(.rounded(size: 12, weight: .medium))
                    .foregroundColor(MojiTheme.secondaryText)
            }

            Divider()
                .background(Color.purple.opacity(0.3))

            // Permissions
            VStack(alignment: .leading, spacing: 10) {
                helpHeading("Permissions", icon: "lock.shield.fill")

                Text("Enable Accessibility for ⌥M hotkey:")
                    .font(.rounded(size: 12, weight: .medium))
                    .foregroundColor(MojiTheme.secondaryText)

                Button(action: openAccessibilitySettings) {
                    HStack(spacing: 6) {
                        Image(systemName: "gear")
                            .font(.system(size: 11, weight: .semibold))
                            .accessibilityHidden(true)
                        Text("Open System Settings")
                            .font(.rounded(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(MojiTheme.fillGradient)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open Accessibility settings")
            }

            Divider()
                .background(Color.purple.opacity(0.3))

            // Styles Explained
            VStack(alignment: .leading, spacing: 8) {
                helpHeading("Emoji Styles", icon: "theatermasks.fill")

                VStack(alignment: .leading, spacing: 4) {
                    styleExplanation(style: "Literal", emoji: "🎯", desc: "dog → 🐕")
                    styleExplanation(style: "Abstract", emoji: "💫", desc: "love → 💫")
                    styleExplanation(style: "Chaotic", emoji: "🤪", desc: "meeting → 🦷")
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(MojiTheme.cardBackground)
        )
    }

    private func helpHeading(_ title: String, icon: String) -> some View {
        Label {
            Text(title)
                .font(.rounded(size: 12, weight: .semibold))
                .foregroundColor(.primary)
        } icon: {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(MojiTheme.accentGradient)
                .accessibilityHidden(true)
        }
        .accessibilityAddTraits(.isHeader)
    }

    private func helpStep(number: String, text: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text(number)
                .font(.rounded(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 22, height: 22)
                .background(
                    Circle()
                        .fill(MojiTheme.fillGradient)
                )

            Text(text)
                .font(.rounded(size: 13, weight: .medium))
                .foregroundColor(.primary)
        }
        .accessibilityElement(children: .combine)
    }

    private func styleExplanation(style: String, emoji: String, desc: String) -> some View {
        HStack(spacing: 8) {
            Text(emoji)
                .font(.system(size: 14))
                .accessibilityHidden(true)

            Text(style)
                .font(.rounded(size: 12, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 55, alignment: .leading)

            Text(desc)
                .font(.rounded(size: 12, weight: .medium))
                .foregroundColor(MojiTheme.secondaryText)
        }
        .accessibilityElement(children: .combine)
    }

    private func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Footer

    private var footerView: some View {
        HStack {
            Button(action: { NSApplication.shared.terminate(nil) }) {
                HStack(spacing: 6) {
                    Image(systemName: "power")
                        .font(.system(size: 11, weight: .semibold))
                        .accessibilityHidden(true)
                    Text("Quit")
                        .font(.rounded(size: 12, weight: .medium))
                }
                .foregroundColor(MojiTheme.secondaryText)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Quit Moji")

            Spacer()

            if let versionLabel {
                Text(versionLabel)
                    .font(.rounded(size: 11, weight: .medium))
                    .foregroundColor(MojiTheme.secondaryText)
                    .accessibilityLabel("Version \(versionLabel.dropFirst())")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(MojiTheme.subtleGradient.opacity(0.5))
    }

    // MARK: - Helpers

    private func copyToClipboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}

#Preview {
    MenuBarView()
}
