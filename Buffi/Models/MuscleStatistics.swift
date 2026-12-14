// Holds calculated training statistics for one muscle group

import Foundation

struct MuscleStatistics: Identifiable {

    let muscle: MuscleGroup

    let primaryDates: [Date]
    let secondaryDates: [Date]

    let primaryExercises: [CompletedExercise]
    let secondaryExercises: [CompletedExercise]

    let weeklyGoal: Int

    // Provides a stable identifier for the item
    var id: String {
        muscle.rawValue
    }

    // Counts distinct days of direct muscle training
    var primaryDays: Int {
        primaryDates.count
    }

    // Counts distinct days of indirect muscle training
    var secondaryDays: Int {
        secondaryDates.count
    }

    // Counts unique dates across direct and indirect training
    var totalTrainingDays: Int {
        Set(primaryDates + secondaryDates).count
    }

    // Checks whether the direct training goal has been reached
    var goalMet: Bool {
        primaryDays >= weeklyGoal
    }

    // Calculates how many more direct training days are needed
    var remainingDays: Int {
        max(0, weeklyGoal - primaryDays)
    }

    // Calculates the fraction of the goal that has been completed
    var progress: Double {
        guard weeklyGoal > 0 else {
            return 0
        }

        return min(
            Double(primaryDays) / Double(weeklyGoal),
            1
        )
    }

    // Adds up the relevant strength training sets
    var totalSets: Int {
        primaryExercises.reduce(0) {
            $0 + $1.sets
        }
    }
}
