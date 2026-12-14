import Foundation
import SwiftData

@Model
class WorkoutDay {
    var id: UUID
    var weekday: Int
    var name: String

    var routine: WorkoutRoutine?

    @Relationship(
        deleteRule: .cascade,
        inverse: \ScheduledExercise.workoutDay
    )
    var exercises: [ScheduledExercise] = []

    init(weekday: Int, name: String = "") {
        self.id = UUID()
        self.weekday = weekday
        self.name = name
    }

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

    var isRestDay: Bool {
        exercises.isEmpty
    }

    var isCardioDay: Bool {
        !exercises.isEmpty &&
        exercises.allSatisfy {
            $0.exercise?.isCardio == true
        }
    }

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
