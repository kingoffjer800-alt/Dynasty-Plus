import Foundation
import SwiftUI
import UIKit

@MainActor
final class DynastyStore: ObservableObject {
    @Published var selectedTab: AppTab = .home
    @Published var detectedVariants: [BTD6Variant] = []
    @Published var selectedVariant: BTD6Variant = .standard
    @Published var showVariantSheet: Bool = false

    @Published var modPacks: [ModPackDraft] = []
    @Published var activeDraftID: UUID?
    @Published var guestLab: GuestLabState = GuestLabState()
    @Published var aiMessages: [AIMessage] = []

    @Published var statusBanner: String?
    @Published var errorBanner: String?

    private let saveURL: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("dynastyplus_v3.json")
    }()

    init() {
        loadOrSeed()
    }

    var activeDraftBinding: Binding<ModPackDraft>? {
        guard let id = activeDraftID, modPacks.contains(where: { $0.id == id }) else { return nil }
        return Binding(
            get: { self.modPacks.first(where: { $0.id == id })! },
            set: { updated in
                if let i = self.modPacks.firstIndex(where: { $0.id == id }) {
                    self.modPacks[i] = updated
                    self.persist()
                }
            }
        )
    }

    // MARK: - Geode-Style Launcher
    func detectInstalledGames() {
        var found: [BTD6Variant] = []
        for v in BTD6Variant.allCases {
            if let url = URL(string: v.launchURLString), UIApplication.shared.canOpenURL(url) {
                found.append(v)
            }
        }
        detectedVariants = found
        if found.count == 1 {
            selectedVariant = found[0]
            statusBanner = "Geode Launcher: Auto-selected \(found[0].rawValue)."
        } else if found.count > 1 {
            showVariantSheet = true
            statusBanner = "Geode Launcher: Multiple BTD6 builds found."
        } else {
            statusBanner = "Geode Launcher: Manual variant selected (\(selectedVariant.shortName))."
        }
    }

    func launchBTD6(withSandboxXPCheck: Bool = true) {
        let enabledSandboxMods = modPacks.filter { $0.isEnabled && $0.scope == .guestLab }
        if withSandboxXPCheck && !enabledSandboxMods.isEmpty && guestLab.xpSimulationEnabled && guestLab.noAccountSandbox {
            let bonus = enabledSandboxMods.count * 250
            guestLab.simulatedSandboxXP += bonus
            statusBanner = "Sandbox XP +\(bonus) (no-account local) · Launching \(selectedVariant.rawValue)..."
        } else {
            statusBanner = "Launching \(selectedVariant.rawValue)..."
        }

        if let url = URL(string: selectedVariant.launchURLString), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            errorBanner = "Could not open \(selectedVariant.launchURLString). Confirm \(selectedVariant.rawValue) is installed."
        }
        persist()
    }

    // MARK: - Mod Maker Actions
    func createNewPack(scope: PluginScope = .guestLab) {
        let pack = ModPackDraft(
            id: UUID(),
            name: "Dynasty Pack #\(modPacks.count + 1)",
            version: "1.0.0",
            scope: scope,
            targetVariant: selectedVariant,
            sandboxXPWhileModded: scope == .guestLab,
            towerRenames: [TowerRenameRule(baseTowerID: "DartMonkey", customName: "Sharp Scout", customModelAsset: "models/dart_scout.usdz")],
            customHeroes: [],
            customBloons: [],
            customPowers: [],
            monkeyKnowledge: [],
            isEnabled: true
        )
        modPacks.insert(pack, at: 0)
        activeDraftID = pack.id
        statusBanner = "Created \(pack.name)."
        persist()
    }

    func togglePack(id: UUID) {
        if let i = modPacks.firstIndex(where: { $0.id == id }) {
            modPacks[i].isEnabled.toggle()
            persist()
        }
    }

    func resetGuestLab() {
        modPacks.removeAll { $0.scope == .guestLab }
        guestLab = GuestLabState()
        statusBanner = "Guest Lab reset (offline sandbox XP cleared)."
        persist()
    }

    // MARK: - Local AI Mod Assistant
    func askAI(_ prompt: String) {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        aiMessages.append(AIMessage(id: UUID(), sender: "You", text: trimmed))

        let lower = trimmed.lowercased()
        var reply = "Drafted a sandbox checklist for \(selectedVariant.shortName): keep custom hero/model paths under assets/models/, verify XP toggle is scoped to Guest Lab, and export JSON before testing."

        if lower.contains("hero") {
            reply = "Custom Hero tip: pair a distinct modelAsset (e.g. heroes/chronos.usdz) with Level 3 (burst/slow) and Level 10 (screen-clear/buff) specs, then attach it to your Guest Lab pack."
        } else if lower.contains("bloon") {
            reply = "Custom Bloon tip: set speedMultiplier (0.6–2.2) and specialTrait (Camo, Lead, Regen, Shield) so Tower Rename & MK counters have clear test cases."
        } else if lower.contains("model") || lower.contains("rename") {
            reply = "Tower Rename & Models: map baseTowerID (DartMonkey, BoomerangMonkey, TackShooter) to a customName + modelAsset path. Remember this pack stays in metadata/manifest form on stock iOS."
        } else if lower.contains("xp") || lower.contains("monkey knowledge") {
            reply = "Sandbox XP & MK: XP accumulation here is strictly a local no-account simulation inside Dynasty+—it does not write to Ninja Kiwi’s live servers."
        }

        aiMessages.append(AIMessage(id: UUID(), sender: "Dynasty AI", text: reply))
        persist()
    }

    // MARK: - Persistence
    private struct Snapshot: Codable {
        var selectedVariant: BTD6Variant
        var modPacks: [ModPackDraft]
        var guestLab: GuestLabState
        var aiMessages: [AIMessage]
    }

    private func persist() {
        let snap = Snapshot(selectedVariant: selectedVariant, modPacks: modPacks, guestLab: guestLab, aiMessages: aiMessages)
        if let data = try? JSONEncoder().encode(snap) {
            try? data.write(to: saveURL, options: .atomic)
        }
    }

    private func loadOrSeed() {
        if let data = try? Data(contentsOf: saveURL),
           let snap = try? JSONDecoder().decode(Snapshot.self, from: data) {
            self.selectedVariant = snap.selectedVariant
            self.modPacks = snap.modPacks
            self.guestLab = snap.guestLab
            self.aiMessages = snap.aiMessages
            self.activeDraftID = snap.modPacks.first?.id
            return
        }

        let starter = ModPackDraft(
            id: UUID(),
            name: "Sandbox Starter Pack",
            version: "1.0.0",
            scope: .guestLab,
            targetVariant: .standard,
            sandboxXPWhileModded: true,
            towerRenames: [
                TowerRenameRule(baseTowerID: "DartMonkey", customName: "Vanguard Dart", customModelAsset: "models/vanguard_dart.usdz"),
                TowerRenameRule(baseTowerID: "MonkeySub", customName: "Sonar Sub", customModelAsset: "models/sonar_sub.usdz")
            ],
            customHeroes: [
                CustomHeroDef(id: UUID(), name: "Aegis", role: "Support / Tactician", modelAsset: "heroes/aegis.usdz", level3Ability: "Pulse Barrier", level10Ability: "Orbital Sweep")
            ],
            customBloons: [
                CustomBloonDef(id: UUID(), name: "Prism Bloon", baseLayer: "Ceramic", speedMultiplier: 1.25, modelAsset: "bloons/prism.usdz", specialTrait: "Refracts Projectiles")
            ],
            customPowers: [
                CustomPowerDef(id: UUID(), name: "EMP Beacon", cooldownSec: 45, effectSummary: "Stuns lead/MOAB class in radius", modelAsset: "powers/emp_beacon.usdz")
            ],
            monkeyKnowledge: [
                MonkeyKnowledgeNode(id: UUID(), tree: "Primary", title: "Reinforced Dart Tips", bonusSummary: "+1 pierce on tier 0-2", unlocked: true)
            ],
            isEnabled: true
        )
        self.modPacks = [starter]
        self.activeDraftID = starter.id
        self.aiMessages = [
            AIMessage(id: UUID(), sender: "Dynasty AI", text: "Ready to help build tower renames, custom heroes, models, new Bloons, Powers, and Monkey Knowledge packs.")
        ]
    }
}
