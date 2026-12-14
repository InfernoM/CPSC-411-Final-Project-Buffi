// Stores a snapshot of an exercise when it is completed

import Foundation
import SwiftData

@Model
class CompletedExercise {
    var id: UUID
    var scheduledExerciseID: UUID

    var exerciseName: String
    var primaryMuscles: [String]
    var secondaryMuscles: [String]
    var category: String

    var sets: Int
    var reps: Int
    var weight: Double
    var duration: Int

    var completedAt: Date

    var session: WorkoutSession?

    // Initializes the completed exercise with the supplied values
    init(
        scheduledExercise: ScheduledExercise,
        completedAt: Date = Date()
    ) {
        self.id = UUID()

        self.scheduledExerciseID =
            scheduledExercise.trackingID

        self.exerciseName =
            scheduledExercise.exercise?.name
            ?? "Unknown Exercise"

        self.primaryMuscles =
            scheduledExercise.exercise?.primaryMuscles
            ?? []

        self.secondaryMuscles =
            scheduledExercise.exercise?.secondaryMuscles
            ?? []

        self.category =
            scheduledExercise.exercise?.category
            ?? "Strength"

        self.sets = scheduledExercise.sets
        self.reps = scheduledExercise.reps
        self.weight = scheduledExercise.weight
        self.duration = scheduledExercise.duration

        self.completedAt = completedAt
    }
}
