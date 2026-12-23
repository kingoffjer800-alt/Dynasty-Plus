import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: DynastyStore

    var body: some View {
        TabView(selection: $store.selectedTab) {
            HomeView()
                .tabItem { Label("Launch", systemImage: "play.circle.fill") }
                .tag(AppTab.home)

            ModMakerView()
                .tabItem { Label("Mod Maker", systemImage: "slider.horizontal.3") }
                .tag(AppTab.maker)

            ModsView()
                .tabItem { Label("Packs", systemImage: "puzzlepiece.extension.fill") }
                .tag(AppTab.mods)

            SocialView()
                .tabItem { Label("Social", systemImage: "person.2.fill") }
                .tag(AppTab.social)

            GuestLabView()
                .tabItem { Label("Guest Lab", systemImage: "flask.fill") }
                .tag(AppTab.guestLab)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(Color(red: 0.70, green: 0.42, blue: 1.0))
        .sheet(isPresented: $store.showVariantSheet) {
            VariantPickerSheet()
        }
    }
}

struct VariantPickerSheet: View {
    @EnvironmentObject private var store: DynastyStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(BTD6Variant.allCases) { v in
                Button {
                    store.selectedVariant = v
                    dismiss()
                } label: {
                    HStack {
                        Label(v.rawValue, systemImage: v.iconName)
                        Spacer()
                        if store.selectedVariant == v {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.purple)
                        }
                    }
                }
            }
            .navigationTitle("Select BTD6")
        }
    }
}
