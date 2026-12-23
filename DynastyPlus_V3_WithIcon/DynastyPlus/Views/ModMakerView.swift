import SwiftUI

struct ModMakerView: View {
    @EnvironmentObject private var store: DynastyStore
    @State private var section = 0
    @State private var aiInput = ""

    // Quick add fields
    @State private var baseTower = "NinjaMonkey"
    @State private var customTowerName = ""
    @State private var towerModel = "models/custom_tower.usdz"

    @State private var heroName = ""
    @State private var heroRole = "DPS / Hybrid"
    @State private var heroModel = "heroes/custom_hero.usdz"

    @State private var bloonName = ""
    @State private var bloonTrait = "Camo + Lead"
    @State private var bloonModel = "bloons/custom_bloon.usdz"

    @State private var powerName = ""
    @State private var powerEffect = "Boosts pierce & attack speed"
    @State private var powerModel = "powers/custom_power.usdz"

    @State private var mkTitle = ""
    @State private var mkTree = "Military"
    @State private var mkBonus = "+10% range"

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.06, green: 0.04, blue: 0.11).ignoresSafeArea()
                if let draftBinding = store.activeDraftBinding {
                    VStack(spacing: 10) {
                        Picker("Draft", selection: $store.activeDraftID) {
                            ForEach(store.modPacks) { p in
                                Text(p.name).tag(Optional(p.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                chip("Towers & Models", idx: 0)
                                chip("Heroes", idx: 1)
                                chip("Bloons", idx: 2)
                                chip("Powers", idx: 3)
                                chip("Monkey Knowledge", idx: 4)
                                chip("AI Helper", idx: 5)
                            }
                            .padding(.horizontal)
                        }

                        Form {
                            switch section {
                            case 0: towersSection(draftBinding)
                            case 1: heroesSection(draftBinding)
                            case 2: bloonsSection(draftBinding)
                            case 3: powersSection(draftBinding)
                            case 4: mkSection(draftBinding)
                            default: aiSection
                            }
                        }
                        .scrollContentBackground(.hidden)
                    }
                } else {
                    ContentUnavailableView("No Pack Selected", systemImage: "plus.square.dashed")
                }
            }
            .navigationTitle("Mod Maker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New Pack") { store.createNewPack(scope: .guestLab) }
                }
            }
        }
    }

    private func chip(_ title: String, idx: Int) -> some View {
        Button(title) { section = idx }
            .font(.caption.bold())
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(section == idx ? Color.purple : Color(red: 0.14, green: 0.09, blue: 0.24), in: Capsule())
            .foregroundStyle(.white)
    }

    private func towersSection(_ draft: Binding<ModPackDraft>) -> some View {
        Group {
            Section("Sandbox XP Rule") {
                Toggle("Earn Simulated XP (No-Account Only)", isOn: draft.sandboxXPWhileModded)
            }
            Section("Rename Tower & Swap Model") {
                TextField("Base Tower ID (e.g. NinjaMonkey)", text: $baseTower)
                TextField("Custom Name", text: $customTowerName)
                TextField("Model Asset Path (.usdz / .glb)", text: $towerModel)
                Button("Add Tower Override") {
                    guard !customTowerName.isEmpty else { return }
                    draft.wrappedValue.towerRenames.append(
                        TowerRenameRule(baseTowerID: baseTower, customName: customTowerName, customModelAsset: towerModel)
                    )
                    customTowerName = ""
                }
            }
            Section("Active Tower Overrides") {
                ForEach(draft.wrappedValue.towerRenames) { r in
                    VStack(alignment: .leading) {
                        Text("\(r.customName) ← \(r.baseTowerID)").font(.headline)
                        Text(r.customModelAsset).font(.caption.monospaced()).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
    }

    private func heroesSection(_ draft: Binding<ModPackDraft>) -> some View {
        Group {
            Section("Add Custom Hero") {
                TextField("Hero Name", text: $heroName)
                TextField("Role", text: $heroRole)
                TextField("Model Asset", text: $heroModel)
                Button("Add Hero") {
                    guard !heroName.isEmpty else { return }
                    draft.wrappedValue.customHeroes.append(
                        CustomHeroDef(id: UUID(), name: heroName, role: heroRole, modelAsset: heroModel, level3Ability: "Surge", level10Ability: "Cataclysm")
                    )
                    heroName = ""
                }
            }
            Section("Heroes") {
                ForEach(draft.wrappedValue.customHeroes) { h in
                    VStack(alignment: .leading) {
                        Text(h.name).font(.headline)
                        Text("\(h.role) · \(h.modelAsset)").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
    }

    private func bloonsSection(_ draft: Binding<ModPackDraft>) -> some View {
        Group {
            Section("Add New Bloon") {
                TextField("Bloon Name", text: $bloonName)
                TextField("Special Trait", text: $bloonTrait)
                TextField("Model Asset", text: $bloonModel)
                Button("Add Bloon") {
                    guard !bloonName.isEmpty else { return }
                    draft.wrappedValue.customBloons.append(
                        CustomBloonDef(id: UUID(), name: bloonName, baseLayer: "Ceramic", speedMultiplier: 1.4, modelAsset: bloonModel, specialTrait: bloonTrait)
                    )
                    bloonName = ""
                }
            }
            Section("Bloons") {
                ForEach(draft.wrappedValue.customBloons) { b in
                    VStack(alignment: .leading) {
                        Text(b.name).font(.headline)
                        Text("\(b.specialTrait) · \(b.modelAsset)").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
    }

    private func powersSection(_ draft: Binding<ModPackDraft>) -> some View {
        Group {
            Section("Add Power") {
                TextField("Power Name", text: $powerName)
                TextField("Effect", text: $powerEffect)
                TextField("Model Asset", text: $powerModel)
                Button("Add Power") {
                    guard !powerName.isEmpty else { return }
                    draft.wrappedValue.customPowers.append(
                        CustomPowerDef(id: UUID(), name: powerName, cooldownSec: 30, effectSummary: powerEffect, modelAsset: powerModel)
                    )
                    powerName = ""
                }
            }
            Section("Powers") {
                ForEach(draft.wrappedValue.customPowers) { p in
                    VStack(alignment: .leading) {
                        Text(p.name).font(.headline)
                        Text("\(p.effectSummary) · \(p.modelAsset)").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
    }

    private func mkSection(_ draft: Binding<ModPackDraft>) -> some View {
        Group {
            Section("Add Monkey Knowledge") {
                TextField("Knowledge Title", text: $mkTitle)
                TextField("Tree (Primary/Military/Magic)", text: $mkTree)
                TextField("Bonus", text: $mkBonus)
                Button("Add MK Node") {
                    guard !mkTitle.isEmpty else { return }
                    draft.wrappedValue.monkeyKnowledge.append(
                        MonkeyKnowledgeNode(id: UUID(), tree: mkTree, title: mkTitle, bonusSummary: mkBonus, unlocked: true)
                    )
                    mkTitle = ""
                }
            }
            Section("Monkey Knowledge") {
                ForEach(draft.wrappedValue.monkeyKnowledge) { k in
                    VStack(alignment: .leading) {
                        Text(k.title).font(.headline)
                        Text("\(k.tree): \(k.bonusSummary)").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
    }

    private var aiSection: some View {
        Group {
            Section("Dynasty AI Helper") {
                ForEach(store.aiMessages) { msg in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(msg.sender).font(.caption.bold()).foregroundStyle(.purple)
                        Text(msg.text).font(.footnote)
                    }
                }
                TextField("Ask for hero, bloon, model, or MK ideas...", text: $aiInput)
                Button("Send to AI") {
                    store.askAI(aiInput)
                    aiInput = ""
                }
            }
        }
        .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
    }
}
