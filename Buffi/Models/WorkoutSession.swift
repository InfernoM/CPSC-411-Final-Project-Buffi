// Stores workout session information and completed exercises

import Foundation
import SwiftData

@Model
class WorkoutSession {
    var id: UUID
    var date: Date
    var routineName: String
    var workoutName: String

    // Defines the relationship and deletes dependent records with their parent
    @Relationship(
        deleteRule: .cascade,
        inverse: \CompletedExercise.session
    )
    var completedExercises: [CompletedExercise] = []

    // Initializes the workout session with the supplied values
    init(
        date: Date = Date(),
        routineName: String,
        workoutName: String
    ) {
        self.id = UUID()
        self.date = date
        self.routineName = routineName
        self.workoutName = workoutName
    }

    // Counts completed exercises
    var completedCount: Int {
        completedExercises.count
    }
}
