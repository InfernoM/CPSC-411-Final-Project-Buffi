// Starts Buffi and registers its persistent data models

import SwiftUI
import SwiftData

@main
struct BuffiApp: App {
    // Builds the interface for the main application scene
    var body: some Scene {
        WindowGroup {
            MainTabView()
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
            CompletedExercise.self,
            DailyWorkout.self
        ])
    }
}
