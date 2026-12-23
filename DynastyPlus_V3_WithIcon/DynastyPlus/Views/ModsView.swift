import SwiftUI

struct ModsView: View {
    @EnvironmentObject private var store: DynastyStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.06, green: 0.04, blue: 0.11).ignoresSafeArea()
                List {
                    ForEach(store.modPacks) { pack in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(pack.name).font(.headline)
                                Text("\(pack.scope.rawValue) · \(pack.targetVariant.shortName)").font(.caption).foregroundStyle(.purple)
                                Text(pack.summary).font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { pack.isEnabled },
                                set: { _ in store.togglePack(id: pack.id) }
                            ))
                            .labelsHidden()
                        }
                        .listRowBackground(Color(red: 0.12, green: 0.08, blue: 0.20))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Mod Packs")
        }
    }
}
