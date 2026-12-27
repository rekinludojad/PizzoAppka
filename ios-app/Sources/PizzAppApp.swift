import SwiftUI

@main
struct PizzAppApp: App {
    @StateObject private var store = DoughStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .tint(Palette.berry)
        }
    }
}

