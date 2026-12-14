import Foundation
import SwiftData

@Model
class ScheduledExercise {
    var id: UUID
    var sets: Int
    var reps: Int
    var weight: Double
    var duration: Int
    var notes: String
    var order: Int

    var originalScheduledExerciseID: UUID?

    var exercise: ExerciseDefinition?
    var workoutDay: WorkoutDay?
    var dailyWorkout: DailyWorkout?

    init(
        exercise: ExerciseDefinition,
        sets: Int = 3,
        reps: Int = 10,
        weight: Double = 0,
        duration: Int = 0,
        notes: String = "",
        order: Int = 0,
        originalScheduledExerciseID: UUID? = nil
    ) {
        self.id = UUID()
        self.exercise = exercise
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.notes = notes
        self.order = order

        self.originalScheduledExerciseID =
            originalScheduledExerciseID
    }

    var trackingID: UUID {
        originalScheduledExerciseID ?? id
    }
}
