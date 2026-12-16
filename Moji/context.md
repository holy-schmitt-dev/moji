# Moji - macOS Menu Bar Emoji App

## Overview
**App Name:** Moji
**Type:** macOS Menu Bar App + System Service
**Purpose:** Analyzes selected text using on-device AI and inserts context-aware emojis.
**Requirements:** macOS 26.2+ (Tahoe, the project's deployment target), Apple Silicon with Apple Intelligence turned on
**Version:** set by MARKETING_VERSION in the Xcode project; the Settings screen reads it from the bundle

## Architecture

### Core Stack
- **Swift** - Primary language
- **SwiftUI** - Menu bar UI with custom styling
- **AppKit** - Menu bar integration, clipboard handling
- **Foundation Models** - Apple's on-device AI for emoji generation
- **ServiceManagement** - Launch at login
- **Carbon** - Global hotkey registration

### Data Flow
1. **User Action:** Select text → Press `⌥M` (or right-click → Services → "Moji This")
2. **Text Capture:** App copies selected text via simulated Cmd+C
3. **AI Processing:** Text sent to Apple's on-device Foundation Models
4. **Output:** Emojis inserted based on user's insertion mode preference

## Features

### Input Methods
- **Global Hotkey:** `⌥M` (Option + M) - works in any app
- **Services Menu:** Right-click → Services → "Moji This"

### Settings
- **Max Emojis:** 1, 2, 3, or Auto (AI decides based on context)
- **Emoji Style:**
  - Literal - Direct visual matches (dog → 🐕)
  - Abstract - Vibes and mood (love → 💫)
  - Chaotic - Weird and fun (meeting → 🦷)
- **Insertion Mode:** Append, Prepend, or Replace (shown as After text, Before text, Replace text)
- **Start at login** and **Save history** switches on the Settings screen

### Other Features
- **History:** Recent emoji conversions with one-click copy. Each entry is the first 50 characters of the text, the emojis and the time; the newest 20 are kept in user defaults (`HistoryStore` in Core/History.swift), the menu shows 5. The "Save history" switch (on when unset) stops new entries; existing ones stay until Clear
- **Launch at login:** Settings switch, on by default for a first launch, via SMAppService
- **Privacy:** All AI processing happens on-device, no data sent externally

## File Structure

```
Moji/
├── MojiApp.swift          # App entry, MenuBarExtra, AppDelegate
├── MenuBarView.swift      # The menu: picks the screen, header, recent list, footer
├── MainScreen.swift       # Draggable emoji selection, style and place words
├── SettingsScreen.swift   # Start at login and Save history as selectable text, help
├── MessageScreen.swift    # First run, working, failures, model unavailable
├── MojiLook.swift         # Type, selection plate, face, button and focus styles
├── AppIcon.icon           # Layered app icon, light and dark
├── Fonts/                 # Bricolage Grotesque and its license (SIL OFL)
├── SettingsManager.swift  # Standard-defaults wrapper over Core/Settings.swift
├── LoginItem.swift        # SMAppService adapter for Core/LaunchAtLogin.swift
├── Core/                  # Pure logic (SwiftPM target MojiCore, tests in Tests/MojiCoreTests)
├── LocalLLMClient.swift   # Apple Foundation Models integration
├── TextProcessor.swift    # Hotkey text processing, clipboard handling
├── ServiceProvider.swift  # NSServices handler for right-click menu
├── HotkeyManager.swift    # Global ⌥M hotkey via Carbon API
├── HistoryManager.swift   # Publishes recent conversions; storage rules in Core/History.swift
└── Info.plist             # LSUIElement, NSServices config
```

## Key Implementation Details

### Apple Foundation Models (LocalLLMClient.swift)
```swift
@available(macOS 26.0, *)
class LocalLLMClient {
    private let model = SystemLanguageModel.default

    func fetchEmojis(for text: String) async throws -> String {
        let session = LanguageModelSession()
        let response = try await session.respond(to: prompt)
        return EmojiText.truncate(response.content, max: maxEmojis)
    }
}
```

### Global Hotkey (HotkeyManager.swift)
- Uses Carbon `RegisterEventHotKey` API
- Registers `⌥M` (Option + M) on app launch
- Triggers `TextProcessor.processSelectedText()`

### Text Processing Flow (TextProcessor.swift)
1. Save current clipboard contents
2. Simulate Cmd+C to copy selected text
3. Send text to LLM (truncated to 500 chars max)
4. Format result based on insertion mode
5. Simulate Cmd+V to paste
6. Restore original clipboard

### Edge Cases Handled
- No text selected → System beep
- Empty/whitespace text → System beep
- Very long text → Truncated to 500 chars for LLM
- Rapid invocations → Blocked while processing
- Model unavailable, model error, no emoji in the answer or Services timeout → Text unchanged, system beep, a message screen in the menu (`MojiStatus`, cleared on the next success or after 8 s)
- Only real emoji are kept from the model output (`EmojiText.isEmoji`); bare digits, `#` and `*` are dropped

### UI
- One idea: the selection is the control. The right edge of the selected emojis sets how many; dragging them up or down sets before, replace or after. The math is in Core/SelectionDrag.swift
- Every drag also works by click, by arrow keys (Tab to the example first) and with VoiceOver (adjust for how many, actions for where)
- Which screen shows is decided in Core/PopoverScreen.swift: a run, then a failure, then model availability, then first run, then main
- First run shows until Accessibility is on or the user picks "Use Services only" (`usesServicesOnly` in user defaults)
- Colors are in Core/Palette.swift, with tests that text passes WCAG AA in light and dark. Type is Bricolage Grotesque
- The example emojis are fixed samples, not model output
- Animations are skipped when Reduce Motion is on. The menu is 380 by 720 points and scrolls on shorter screens

## Permissions Required

### Accessibility
Required for global hotkey to simulate copy/paste keystrokes.
- System Settings → Privacy & Security → Accessibility → Enable Moji

### Login Items
On by default for a first launch via SMAppService. The "Start at login" switch in Settings turns it off or on; once off, Moji leaves it off.

## Distribution

### Building
1. Xcode: Product → Archive
2. Organizer: Distribute App → Copy App
3. Run: `./scripts/create-dmg.sh /path/to/Moji.app`

### DMG Features
- Custom dark gradient background
- "Drag to Install" text with arrow
- Applications folder shortcut

### Gatekeeper
Releases are signed. Signing and notarizing happen outside this repo; no step here bypasses Gatekeeper.

## Repository
- **GitHub:** https://github.com/holy-schmitt-dev/moji
- **License:** MIT
