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
        .modelContainer(for: [
            Exercise.self,
            ExerciseDefinition.self,
            WorkoutRoutine.self,
            WorkoutDay.self,
            ScheduledExercise.self,
            WorkoutSession.self,
            CompletedExercise.self
        ])
    }
}
