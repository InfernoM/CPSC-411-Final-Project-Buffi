import SwiftUI
import SwiftData

@main
struct BuffiApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
            }
            .preferredColorScheme(.dark)
            .tint(.blue)
        }
        .modelContainer(for: Exercise.self)
    }
}