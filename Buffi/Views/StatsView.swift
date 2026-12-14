import SwiftUI
import SwiftData

struct StatsView: View {

    @Query(sort: \CompletedExercise.completedAt, order: .reverse)
    private var completedExercises: [CompletedExercise]

    @State private var selectedWeek = Date()

    // MARK: - Weekly Statistics

    private var statistics: [MuscleStatistics] {

        MuscleStatisticsService.calculateStatistics(
            records: completedExercises,
            date: selectedWeek
        )
    }

    private var weeklyExercises: [CompletedExercise] {

        MuscleStatisticsService.weeklyRecords(
            from: completedExercises,
            date: selectedWeek
        )
    }

    private var completedMuscleGroups: Int {

        statistics.filter {
            $0.goalMet
        }.count
    }

    private var coveragePercentage: Double {

        MuscleStatisticsService.coveragePercentage(
            statistics: statistics
        )
    }

    private var trainingDays: Int {

        MuscleStatisticsService.trainingDays(
            from: weeklyExercises
        )
    }

    private var totalSets: Int {

        MuscleStatisticsService.totalSets(
            from: weeklyExercises
        )
    }

    private var cardioMinutes: Int {

        MuscleStatisticsService.cardioMinutes(
            from: weeklyExercises
        )
    }

    private var isCurrentWeek: Bool {

        MuscleStatisticsService.calendar.isDate(
            selectedWeek,
            equalTo: Date(),
            toGranularity: .weekOfYear
        )
    }

    private var goalMetMuscles: [String] {

        statistics
            .filter { $0.goalMet }
            .map { $0.muscle.rawValue }
    }

    private var partialMuscles: [String] {

        statistics
            .filter {
                !$0.goalMet && $0.primaryDays > 0
            }
            .map { $0.muscle.rawValue }
    }

    // MARK: - Main View

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                weekSelector

                coverageCard

                weeklySummary

                muscleHeatMap

                Text("Muscle Groups")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Tap a muscle group to view its training details.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ForEach(statistics) { muscle in

                    NavigationLink {

                        MuscleGroupDetailView(
                            statistics: muscle
                        )

                    } label: {

                        muscleRow(muscle)
                    }
                    .buttonStyle(.plain)
                }

                historyButton
            }
            .padding()
        }
        .navigationTitle("Statistics")
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Week Selector

    private var weekSelector: some View {

        HStack {

            Button {

                changeWeek(by: -1)

            } label: {

                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundStyle(.blue)
                    .padding(12)
            }

            Spacer()

            VStack(spacing: 5) {

                Text(
                    isCurrentWeek
                        ? "This Week"
                        : "Previous Week"
                )
                .font(.headline)

                Text(
                    MuscleStatisticsService.weekLabel(
                        for: selectedWeek
                    )
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)

                if !isCurrentWeek {

                    Button("Back to This Week") {

                        withAnimation {
                            selectedWeek = Date()
                        }
                    }
                    .font(.caption)
                }
            }

            Spacer()

            Button {

                changeWeek(by: 1)

            } label: {

                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundStyle(
                        isCurrentWeek
                            ? Color.gray
                            : Color.blue
                    )
                    .padding(12)
            }
            .disabled(isCurrentWeek)
        }
        .padding(8)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func changeWeek(by amount: Int) {

        guard let newDate =
            MuscleStatisticsService.calendar.date(
                byAdding: .weekOfYear,
                value: amount,
                to: selectedWeek
            ) else {
                return
            }

        guard newDate <= Date() else {
            return
        }

        withAnimation {
            selectedWeek = newDate
        }
    }

    // MARK: - Coverage Card

    private var coverageCard: some View {

        VStack(alignment: .leading, spacing: 20) {

            HStack(spacing: 20) {

                VStack(alignment: .leading, spacing: 10) {

                    Text("Weekly Muscle Coverage")
                        .font(.headline)

                    Text(
                        "\(completedMuscleGroups) / \(statistics.count)"
                    )
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.green)

                    Text("Muscle groups meeting goal")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                ZStack {

                    Circle()
                        .stroke(
                            Color.gray.opacity(0.25),
                            lineWidth: 10
                        )

                    Circle()
                        .trim(
                            from: 0,
                            to: coveragePercentage / 100
                        )
                        .stroke(
                            Color.green,
                            style: StrokeStyle(
                                lineWidth: 10,
                                lineCap: .round
                            )
                        )
                        .rotationEffect(.degrees(-90))

                    Text(
                        "\(Int(coveragePercentage.rounded()))%"
                    )
                    .font(.title3)
                    .fontWeight(.bold)
                }
                .frame(width: 85, height: 85)
            }

            ProgressView(
                value: coveragePercentage,
                total: 100
            )
            .tint(.green)

            Text("Goal: Train each muscle group directly on at least two days per week.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Weekly Summary

    private var weeklySummary: some View {

        VStack(spacing: 12) {

            HStack(spacing: 12) {

                summaryCard(
                    title: "Training Days",
                    value: "\(trainingDays)",
                    icon: "calendar",
                    color: .blue
                )

                summaryCard(
                    title: "Exercises",
                    value: "\(weeklyExercises.count)",
                    icon: "dumbbell.fill",
                    color: .blue
                )
            }

            HStack(spacing: 12) {

                summaryCard(
                    title: "Strength Sets",
                    value: "\(totalSets)",
                    icon: "square.stack.fill",
                    color: .green
                )

                summaryCard(
                    title: "Cardio Minutes",
                    value: "\(cardioMinutes)",
                    icon: "figure.run",
                    color: .orange
                )
            }
        }
    }

    private func summaryCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Muscle Heat Map

    private var muscleHeatMap: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Muscle Heat Map")
                .font(.title2)
                .fontWeight(.bold)

            Text("Visual overview of your direct muscle training this week.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            MuscleBodyView(
                primaryMuscles: goalMetMuscles,
                secondaryMuscles: partialMuscles,
                primaryColor: .green,
                secondaryColor: .orange,
                otherColor: .red,
                primaryLabel: "Goal Met",
                secondaryLabel: "1 Day",
                otherLabel: "0 Days"
            )
        }
    }

    // MARK: - Muscle Row

    private func muscleRow(
        _ muscle: MuscleStatistics
    ) -> some View {

        let color: Color = muscle.goalMet
            ? .green
            : muscle.primaryDays > 0
                ? .orange
                : .red

        return VStack(alignment: .leading, spacing: 12) {

            HStack {

                Text(muscle.muscle.rawValue)
                    .font(.headline)

                Spacer()

                Text(
                    "\(muscle.primaryDays) / \(muscle.weeklyGoal) days"
                )
                .font(.subheadline)
                .foregroundStyle(color)

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ProgressView(
                value: muscle.progress,
                total: 1
            )
            .tint(color)

            HStack {

                Text(
                    "\(muscle.secondaryDays) indirect training days"
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                Spacer()

                if muscle.goalMet {

                    Label(
                        "Goal Met",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.green)

                } else {

                    Text(
                        "\(muscle.remainingDays) day(s) remaining"
                    )
                    .font(.caption)
                    .foregroundStyle(color)
                }
            }
        }
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Workout History

    private var historyButton: some View {

        NavigationLink {

            WorkoutHistoryView(
                records: weeklyExercises
            )

        } label: {

            HStack {

                Image(systemName: "clock.arrow.circlepath")
                    .font(.title2)

                VStack(alignment: .leading, spacing: 5) {

                    Text("Workout History")
                        .font(.headline)

                    Text("View completed exercises for this week.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
            }
            .padding()
            .foregroundStyle(.blue)
            .background(Color(white: 0.10))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}
