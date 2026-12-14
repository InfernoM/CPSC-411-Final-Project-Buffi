// Represents a weekday in a repeating workout routine

import Foundation
import SwiftData

@Model
class WorkoutDay {
    var id: UUID
    var weekday: Int
    var name: String

    var routine: WorkoutRoutine?

    // Defines the relationship and deletes dependent records with their parent
    @Relationship(
        deleteRule: .cascade,
        inverse: \ScheduledExercise.workoutDay
    )
    var exercises: [ScheduledExercise] = []

    // Initializes the workout day with the supplied values
    init(weekday: Int, name: String = "") {
        self.id = UUID()
        self.weekday = weekday
        self.name = name
    }

    // Converts the weekday number into a day name
    var dayName: String {
        switch weekday {
        case 1: return "Sunday"
        case 2: return "Monday"
        case 3: return "Tuesday"
        case 4: return "Wednesday"
        case 5: return "Thursday"
        case 6: return "Friday"
        case 7: return "Saturday"
        default: return "Unknown"
        }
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
