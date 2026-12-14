// Stores a workout routine and its associated days

import Foundation
import SwiftData

@Model
class WorkoutRoutine {
    var id: UUID
    var name: String
    var routineDescription: String
    var goal: String
    var difficulty: String
    var isPreset: Bool
    var isActive: Bool
    var createdAt: Date

    // Defines the relationship and deletes dependent records with their parent
    @Relationship(
        deleteRule: .cascade,
        inverse: \WorkoutDay.routine
    )
    var days: [WorkoutDay] = []

    // Initializes the workout routine with the supplied values
    init(
        name: String,
        routineDescription: String = "",
        goal: String = "",
        difficulty: String = "",
        isPreset: Bool = false,
        isActive: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.routineDescription = routineDescription
        self.goal = goal
        self.difficulty = difficulty
        self.isPreset = isPreset
        self.isActive = isActive
        self.createdAt = Date()
    }
}
