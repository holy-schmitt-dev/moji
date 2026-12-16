# Moji: rules for every job

Moji is a free, open-source macOS menu bar app that adds context-aware emojis to selected text using Apple's on-device model. Hotkey Option+M and a Services entry. Overview: Moji/context.md. Read only the parts your job touches; don't paste them.

## This repo is public
- Everything committed is published to a public GitHub repo. No secrets, tokens, internal studio names, internal URLs, personal names, personal email addresses, home folder paths or Xcode user folders in code, docs, tests, comments or commit messages.
- The only public contact is help@holyschmittstudios.dev. Copyright holder: Holy Schmitt Studios LLC.
- Never edit git config. Never add .gitlab-ci.yml or .github/workflows (no CI; tests run locally with `swift test`).
- Commit messages never carry Co-Authored-By or any other tool attribution trailer. The repo settings file under .claude turns attribution off; keep it.

## Local only
- Text never leaves the device: no URLSession, sockets, analytics, crash reporters or third-party SDKs. Opening a URL in the browser from an explicit click is the only exception.

## Build and test
- There is no Xcode build on the bridge. Testable logic lives in the SwiftPM target MojiCore (Moji/Core), which the Xcode project also compiles because the Moji folder is a synchronized group. Keep AppKit views, the menu bar and FoundationModels calls in the app files; keep pure logic and small protocols in Moji/Core with tests under Tests/MojiCoreTests.
- Run `swift test` once near the end. Don't edit Moji.xcodeproj, signing, entitlements or the DMG scripts unless the job says so.

## Quality
- Least-code ladder: reuse what exists, then the Swift standard library or Apple frameworks, then the minimum new code. No new dependency without a one-line reason in the MR (prefer none).
- Never delete, skip or weaken a test, timeout or check to get green. List any real test change under `Gate edits:` in the MR.
- Accessibility: every control has a label, keyboard reachable, honors Reduce Motion, text passes WCAG AA.
- Copy is plain and describes only what the code does.
- Every MR carries the evidence block: Tests run (with short head SHA), Review findings, QA (a menu bar app can't be driven here: say `blocked` and why), Privacy/terms, Gate edits, plus Legal/a11y for UI or public docs.

## Lessons
