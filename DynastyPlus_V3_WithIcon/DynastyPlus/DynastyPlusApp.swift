import SwiftUI

@main
struct DynastyPlusApp: App {
    @StateObject private var store = DynastyStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .onAppear {
                    store.detectInstalledGames()
                }
        }
    }
}
