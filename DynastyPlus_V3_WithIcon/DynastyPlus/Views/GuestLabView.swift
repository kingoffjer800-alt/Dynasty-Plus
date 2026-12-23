import SwiftUI

struct GuestLabView: View {
    @EnvironmentObject private var store: DynastyStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.06, green: 0.04, blue: 0.11).ignoresSafeArea()
                Form {
                    Section("No-Account Sandbox") {
                        Toggle("Offline Only", isOn: $store.guestLab.offlineOnly)
                        Toggle("XP Simulation While Modded", isOn: $store.guestLab.xpSimulationEnabled)
                        LabeledContent("Simulated XP", value: "\(store.guestLab.simulatedSandboxXP)")
                        Text(store.guestLab.notes).font(.caption).foregroundStyle(.secondary)
                    }
                    .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))

                    Section("Reset") {
                        Button("Reset Guest Lab", role: .destructive) {
                            store.resetGuestLab()
                        }
                    }
                    .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Guest Lab")
        }
    }
}
