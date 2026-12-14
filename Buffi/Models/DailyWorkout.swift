// Stores a customized workout for a specific calendar date

import Foundation
import SwiftData

@Model
class DailyWorkout {
    var id: UUID
    var date: Date
    var routineID: UUID
    var name: String

    // Defines the relationship and deletes dependent records with their parent
    @Relationship(
        deleteRule: .cascade,
        inverse: \ScheduledExercise.dailyWorkout
    )
    var exercises: [ScheduledExercise] = []

    // Initializes the daily workout with the supplied values
    init(
        date: Date,
        routineID: UUID,
        name: String
    ) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.routineID = routineID
        self.name = name
    }

    // Checks whether the day has no scheduled exercises
    var isRestDay: Bool {
        exercises.isEmpty
    }

    // Checks whether all scheduled exercises are cardio
    var isCardioDay: Bool {
        !exercises.isEmpty &&
        exercises.allSatisfy {
            $0.exercise?.isCardio == true
        }
    }

    // Determines the workout name based on its scheduled exercises
    var displayName: String {
        if isRestDay {
            return "Rest Day"
        }

        if isCardioDay {
            return "Cardio Day"
        }

        return name.isEmpty ? "Workout Day" : name
    }
}
