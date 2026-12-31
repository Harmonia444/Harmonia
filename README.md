# Harmonia — Dopamine-style UI

SwiftUI shell that mirrors the Dopamine look: dark purple gradient glow, big
circular Jailbreak button with ring progress, status, device card, log console,
and a settings sheet. UI-only — the "Jailbreak" flow is a staged animation, no
exploit code.

## Build on GitHub (unsigned IPA)

1. Push this folder to a GitHub repo.
2. Repo → Actions → **Build IPA** → Run workflow.
3. Download the `Harmonia-ipa` artifact → `Harmonia.ipa`.
4. Sign it to install with Sideloadly or AltStore/SideStore (free Apple ID = 7 days).

## Local build

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project Harmonia.xcodeproj -target Harmonia \
  -configuration Release -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO build
```

## Files

- `HarmoniaApp.swift` — entry point
- `Models.swift` — `AppState`, phase/progress, color palette
- `RootView.swift` — root
- `HomeView.swift` — Dopamine main screen
- `SettingsView.swift` — settings sheet
