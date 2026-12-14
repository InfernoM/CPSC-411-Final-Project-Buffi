import Foundation

struct MuscleStatisticsService {

    static let weeklyGoal = 2

    static var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }

    // MARK: - Week Interval

    static func weekInterval(
        for date: Date
    ) -> DateInterval? {

        calendar.dateInterval(
            of: .weekOfYear,
            for: date
        )
    }

    // MARK: - Weekly Records

    static func weeklyRecords(
        from records: [CompletedExercise],
        date: Date
    ) -> [CompletedExercise] {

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

    static func uniqueDates(
        from records: [CompletedExercise]
    ) -> [Date] {

        let dates = records.map {
            calendar.startOfDay(for: $0.completedAt)
        }

        return Array(Set(dates)).sorted()
    }

    // MARK: - Total Training Days

    static func trainingDays(
        from records: [CompletedExercise]
    ) -> Int {

        uniqueDates(from: records).count
    }

    // MARK: - Total Strength Sets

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

    static func coveragePercentage(
        statistics: [MuscleStatistics]
    ) -> Double {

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

    static func weekLabel(
        for date: Date
    ) -> String {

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
