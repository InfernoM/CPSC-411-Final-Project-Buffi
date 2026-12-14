import SwiftUI

@main
struct BuffiApp: App {
    @StateObject private var store = ExerciseStore.shared

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
            }
            .environmentObject(store)
            .preferredColorScheme(.dark)
            .tint(.blue)
        }
    }
}
