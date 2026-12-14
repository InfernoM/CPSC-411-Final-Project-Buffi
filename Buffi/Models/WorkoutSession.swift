import Foundation
import SwiftData

@Model
class WorkoutSession {
    var id: UUID
    var date: Date
    var routineName: String
    var workoutName: String

    @Relationship(
        deleteRule: .cascade,
        inverse: \CompletedExercise.session
    )
    var completedExercises: [CompletedExercise] = []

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

    var completedCount: Int {
        completedExercises.count
    }
}
