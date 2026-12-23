import SwiftUI

struct SocialView: View {
    @EnvironmentObject private var store: DynastyStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.06, green: 0.04, blue: 0.11).ignoresSafeArea()
                List {
                    Section("Guest Lab") {
                        Button {
                            store.selectedTab = .guestLab
                        } label: {
                            HStack {
                                Image(systemName: "flask.fill").foregroundStyle(.purple)
                                VStack(alignment: .leading) {
                                    Text("Open Guest Lab").font(.headline)
                                    Text("No-account sandbox · XP simulation").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                        }
                        .listRowBackground(Color(red: 0.15, green: 0.09, blue: 0.26))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Social")
        }
    }
}
