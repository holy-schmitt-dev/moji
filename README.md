# ✨ Moji

A macOS menu bar app that uses Apple's on-device AI to add emojis that fit your text.

Select any text, press `⌥M`, and Moji adds emojis that match it, all processed locally on your Mac.

<p align="center">
  <img src=".github/screenshot-light.png" width="45%" alt="Moji menu in light mode: two sample emojis selected after the words meeting at 9, style and placement choices, and recent conversions">
  &nbsp;&nbsp;
  <img src=".github/screenshot-dark.png" width="45%" alt="Moji menu in dark mode: two sample emojis selected after the words meeting at 9, style and placement choices, and recent conversions">
</p>

<p align="center">
  <a href="https://github.com/holy-schmitt-dev/moji/releases/latest/download/Moji-1.2.0.dmg">
    <img src="https://img.shields.io/badge/Download-Moji%20for%20Mac-7C3AED?style=for-the-badge&logo=apple&logoColor=white" alt="Download Moji">
  </a>
</p>

## Features

- **On-Device AI** — Uses Apple's Foundation Models for private emoji suggestions
- **Global Hotkey** — Press `⌥M` (Option + M) from any app to mojify selected text
- **Services Menu** — Right-click → Services → "Moji This" as an alternative
- **Three Styles**
  - **Literal** — Direct visual matches (dog → 🐕)
  - **Abstract** — Vibes and mood (love → 💫)
  - **Chaotic** — Weird and fun (meeting → 🦷)
- **Smart Emoji Count** — Choose 1, 2, 3, or let AI decide with "Auto" mode
- **Configurable** — Put emojis before or after your text, or replace it
- **History** — Click a recent conversion to copy its emojis; turn off "Save history" to stop saving them
- **Launch at Login** — On by default; turn it off in Settings
- **Privacy First** — Everything runs locally, no data leaves your Mac

## Requirements

- macOS 26.2 (Tahoe) or later
- Apple Silicon Mac with Apple Intelligence turned on

## Installation

### Download

1. Download the latest `.dmg` from [Releases](https://github.com/holy-schmitt-dev/moji/releases)
2. Open the `.dmg` and drag Moji to your Applications folder
3. Open Moji once. This download is signed with a Developer ID but not yet notarized, so macOS will say it can't verify the developer. Click **Done**.
4. Open **System Settings**, then **Privacy & Security**, scroll down, and click **Open Anyway** next to the Moji message, then confirm. You only need to do this once. (Right-click → Open no longer skips this step on current macOS.)
5. Grant Accessibility permissions when prompted (required for the `⌥M` hotkey)

The `.dmg` also includes these steps in "How to open Moji.txt".

## Usage

1. **Select any text** in any application
2. **Press `⌥M`** (Option + M)
3. **Done!** Emojis are automatically inserted

### Alternative: Services Menu

1. Select text
2. Right-click → Services → **Moji This**

### Settings

Click the menu bar icon. The selected emojis in the example are the control:

- **How many** — Drag the right edge, or click a number, to choose 1, 2, 3 or Auto (the model picks 1 to 5)
- **Where they go** — Drag the emojis up or down, or click **Before text**, **Replace text** or **After text**
- **Style** — Choose Literal, Abstract, or Chaotic

With the keyboard, press Tab until the example is outlined, then use the left and right arrows for how many and the up and down arrows for where.

Click **Settings** at the bottom for the rest. Selected text means on:

- **Start at login** — Start Moji when you log in
- **Save history** — Keep a list of recent conversions (on by default)

## Permissions

Moji requires **Accessibility** access to use the global hotkey:

1. Open **System Settings**
2. Go to **Privacy & Security → Accessibility**
3. Enable **Moji**

The app will prompt you on first launch, or you can click "Open System Settings" in the app. To go without it, click "Use Services only".

## Building from Source

```bash
# Clone the repository
git clone https://github.com/holy-schmitt-dev/moji.git
cd moji

# Open in Xcode
open Moji.xcodeproj

# Build and run (⌘R)
```

Requires Xcode with the macOS 26.2 SDK or later. Run the logic tests with `swift test`.

## Privacy

- **On-device only.** Moji sends the selected text (up to the first 500 characters) to Apple's on-device Foundation Models. Moji itself makes no network requests and has no analytics, tracking or crash reporting.
- **Clipboard.** With the `⌥M` hotkey, Moji briefly copies and pastes through the clipboard to read and replace your selection, then puts your previous clipboard contents back. It keeps nothing from the clipboard.
- **History.** When "Save history" is on (the default), each successful conversion saves the first 50 characters of the selected text, the emojis and the time. Moji keeps the 20 most recent entries and shows the latest 5 in the menu.
- **Where it's stored.** History and your settings are kept in Moji's preferences (macOS user defaults) on your Mac. They aren't sent anywhere.
- **Turning it off.** Click **Settings**, then "Save history", to stop saving new entries. Entries already saved stay until you click **Clear** next to Recent, which deletes them all.

## License

MIT License — see [LICENSE](LICENSE) for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Credits

Built with ❤️ using SwiftUI and Apple Foundation Models. Type is [Bricolage Grotesque](https://github.com/ateliertriay/bricolage), bundled under the [SIL Open Font License](Moji/Fonts/OFL-BricolageGrotesque.txt).

---

**[Download Moji](https://github.com/holy-schmitt-dev/moji/releases)** and start adding emojis to everything ✨
