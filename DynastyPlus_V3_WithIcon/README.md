# Dynasty+ — Geode-Style Launcher & Mod Maker (V3.0)

Native iOS 17+ SwiftUI project for **Dynasty+** with a Geode-style BTD6 launcher flow and an in-app **Mod Maker** (offline/no-account sandboxed metadata & pack builder).

## What’s Included
- **Geode-Style Launcher (`HomeView.swift`, `DynastyStore.swift`)**: Detects BTD6 variants via documented URL schemes, supports manual selection, and launches BTD6 directly.
- **Mod Maker (`ModMakerView.swift`, `DynastyModels.swift`)**:
  - Tower renaming & custom hero presets
  - Sandboxed offline XP-on-mod toggle (explicitly marked *No-Account Sandbox Only*)
  - Custom model / mesh override entries (e.g., `.glb`/`.obj`/`.usdz` asset refs)
  - New Bloons definitions, Powers, and Monkey Knowledge nodes
  - Local AI Mod Assistant (rule-based + template generator offline; optional bring-your-own-key hook noted as unimplemented)
- **Plugin Manager (`ModsView.swift`)**: Toggle, inspect, and export/import JSON mod packs for Main or Guest Lab.
- **Guest Lab (`GuestLabView.swift`, `SocialView.swift`)**: Offline-first sandboxed workspace reachable from both its tab and Social.

## Honest Platform Boundaries
- Launching BTD6 uses documented URL schemes (`btd6://`, etc.); it does **not** inject code into BTD6, clone BTD6's binary, or bypass iOS sandboxing/signing.
- XP/progression toggles in Mod Maker are **local metadata/simulation flags** inside Dynasty+—they cannot grant real server-verified XP or rewards in Ninja Kiwi’s live BTD6 account.
