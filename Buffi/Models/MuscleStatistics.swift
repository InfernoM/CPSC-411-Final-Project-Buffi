import Foundation

struct MuscleStatistics: Identifiable {

    let muscle: MuscleGroup

    let primaryDates: [Date]
    let secondaryDates: [Date]

    let primaryExercises: [CompletedExercise]
    let secondaryExercises: [CompletedExercise]

    let weeklyGoal: Int

    var id: String {
        muscle.rawValue
    }

    var primaryDays: Int {
        primaryDates.count
    }

    var secondaryDays: Int {
        secondaryDates.count
    }

    var totalTrainingDays: Int {
        Set(primaryDates + secondaryDates).count
    }

    var goalMet: Bool {
        primaryDays >= weeklyGoal
    }

    var remainingDays: Int {
        max(0, weeklyGoal - primaryDays)
    }

    var progress: Double {
        guard weeklyGoal > 0 else {
            return 0
        }

        return min(
            Double(primaryDays) / Double(weeklyGoal),
            1
        )
    }

    var totalSets: Int {
        primaryExercises.reduce(0) {
            $0 + $1.sets
        }
    }
}
