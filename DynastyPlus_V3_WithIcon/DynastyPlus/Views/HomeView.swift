import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DynastyStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.06, green: 0.04, blue: 0.11).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if let err = store.errorBanner {
                            banner(err, color: .red)
                        } else if let status = store.statusBanner {
                            banner(status, color: .purple)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("Geode-Style Launcher", systemImage: "sparkles")
                                    .font(.headline)
                                Spacer()
                                Button("Scan") { store.detectInstalledGames() }
                                    .font(.caption.bold())
                            }

                            Picker("Variant", selection: $store.selectedVariant) {
                                ForEach(BTD6Variant.allCases) { v in
                                    Text(v.shortName).tag(v)
                                }
                            }
                            .pickerStyle(.segmented)

                            Button {
                                store.launchBTD6()
                            } label: {
                                Label("Launch \(store.selectedVariant.rawValue)", systemImage: "play.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.purple)
                        }
                        .padding()
                        .background(Color(red: 0.12, green: 0.08, blue: 0.20), in: RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Sandbox XP (No-Account)")
                                    .font(.headline)
                                Spacer()
                                Text("\(store.guestLab.simulatedSandboxXP) XP")
                                    .font(.title3.monospaced().bold())
                                    .foregroundStyle(.purple)
                            }
                            Text("Active mods in Guest Lab earn local simulated XP when launching. Live Ninja Kiwi accounts are never modified.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(Color(red: 0.12, green: 0.08, blue: 0.20), in: RoundedRectangle(cornerRadius: 16))

                        Button {
                            store.selectedTab = .maker
                        } label: {
                            HStack {
                                Image(systemName: "slider.horizontal.3").foregroundStyle(.purple)
                                Text("Open Mod Maker")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                            .padding()
                            .background(Color(red: 0.14, green: 0.09, blue: 0.24), in: RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                }
            }
            .navigationTitle("Dynasty+")
        }
    }

    private func banner(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.footnote)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(0.22), in: RoundedRectangle(cornerRadius: 12))
    }
}
