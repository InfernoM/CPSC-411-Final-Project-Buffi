import Foundation
import SwiftData

@Model
class DailyWorkout {
    var id: UUID
    var date: Date
    var routineID: UUID
    var name: String

    @Relationship(
        deleteRule: .cascade,
        inverse: \ScheduledExercise.dailyWorkout
    )
    var exercises: [ScheduledExercise] = []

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
