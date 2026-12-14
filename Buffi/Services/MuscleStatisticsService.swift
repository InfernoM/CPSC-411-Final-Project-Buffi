// Calculates weekly training statistics from completed exercises

import Foundation

struct MuscleStatisticsService {

    // Sets the weekly direct training goal for each muscle group
    static let weeklyGoal = 2

    // Provides the calendar used for date calculations
    static var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }

    // MARK: - Week Interval

    // Finds the start and end of the selected week
    static func weekInterval(
        for date: Date
    ) -> DateInterval? {

        calendar.dateInterval(
            of: .weekOfYear,
            for: date
        )
    }

    // MARK: - Weekly Records

    // Filters completion records to the selected week through today
    static func weeklyRecords(
        from records: [CompletedExercise],
        date: Date
    ) -> [CompletedExercise] {

        // Checks that the required values are available before continuing
        guard let interval = weekInterval(
            for: date
        ) else {
            return []
        }

        let today = calendar.startOfDay(for: Date())

        return records.filter {
            $0.completedAt >= interval.start &&
            $0.completedAt < interval.end &&
            calendar.startOfDay(for: $0.completedAt) <= today
        }
    }

    // MARK: - Muscle Statistics

    // Calculates direct and indirect training statistics for each muscle group
    static func calculateStatistics(
        records: [CompletedExercise],
        date: Date
    ) -> [MuscleStatistics] {

        let weeklyExercises = weeklyRecords(
            from: records,
            date: date
        )

        return MuscleGroup.allCases.map { muscle in

            let primaryExercises = weeklyExercises.filter {
                $0.primaryMuscles.contains(muscle.rawValue)
            }

            let secondaryExercises = weeklyExercises.filter {
                $0.secondaryMuscles.contains(muscle.rawValue) &&
                !$0.primaryMuscles.contains(muscle.rawValue)
            }

            let primaryDates = uniqueDates(
                from: primaryExercises
            )

            let secondaryDates = uniqueDates(
                from: secondaryExercises
            )

            return MuscleStatistics(
                muscle: muscle,
                primaryDates: primaryDates,
                secondaryDates: secondaryDates,
                primaryExercises: primaryExercises,
                secondaryExercises: secondaryExercises,
                weeklyGoal: weeklyGoal
            )
        }
    }

    // MARK: - Unique Training Dates

    // Returns distinct calendar dates from completed exercise records
    static func uniqueDates(
        from records: [CompletedExercise]
    ) -> [Date] {

        let dates = records.map {
            calendar.startOfDay(for: $0.completedAt)
        }

        return Array(Set(dates)).sorted()
    }

    // MARK: - Total Training Days

    // Counts distinct days with completed exercises
    static func trainingDays(
        from records: [CompletedExercise]
    ) -> Int {

        uniqueDates(from: records).count
    }

    // MARK: - Total Strength Sets

    // Adds up the relevant strength training sets
    static func totalSets(
        from records: [CompletedExercise]
    ) -> Int {

        records
            .filter { $0.category != "Cardio" }
            .reduce(0) {
                $0 + $1.sets
            }
    }

    // MARK: - Total Cardio Minutes

    // Adds up the duration of completed cardio exercises
    static func cardioMinutes(
        from records: [CompletedExercise]
    ) -> Int {

        records
            .filter { $0.category == "Cardio" }
            .reduce(0) {
                $0 + $1.duration
            }
    }

    // MARK: - Muscle Coverage

    // Calculates the percentage of muscle groups meeting their goal
    static func coveragePercentage(
        statistics: [MuscleStatistics]
    ) -> Double {

        // Checks that the required values are available before continuing
        guard !statistics.isEmpty else {
            return 0
        }

        let completed = statistics.filter {
            $0.goalMet
        }.count

        return Double(completed) /
               Double(statistics.count) * 100
    }

    // MARK: - Week Label

    // Formats the selected week's date range
    static func weekLabel(
        for date: Date
    ) -> String {

        // Checks that the required values are available before continuing
        guard let interval = weekInterval(
            for: date
        ),
        let endDate = calendar.date(
            byAdding: .day,
            value: -1,
            to: interval.end
        ) else {
            return ""
        }

        let start = interval.start.formatted(
            .dateTime.month(.abbreviated).day()
        )

        let end = endDate.formatted(
            .dateTime.month(.abbreviated).day()
        )

        return "\(start) – \(end)"
    }
}
