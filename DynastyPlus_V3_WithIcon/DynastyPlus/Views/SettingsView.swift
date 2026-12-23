import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: DynastyStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.06, green: 0.04, blue: 0.11).ignoresSafeArea()
                Form {
                    Section("Launcher") {
                        Picker("Default BTD6", selection: $store.selectedVariant) {
                            ForEach(BTD6Variant.allCases) { v in
                                Text(v.rawValue).tag(v)
                            }
                        }
                    }
                    .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))

                    Section("Honest Scope") {
                        Text("Dynasty+ launches BTD6 via URL schemes and stores local mod-maker definitions (tower renames, custom heroes, models, Bloons, Powers, MK, and simulated XP). It does not inject code into BTD6 or alter live Ninja Kiwi accounts.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
    }
}
