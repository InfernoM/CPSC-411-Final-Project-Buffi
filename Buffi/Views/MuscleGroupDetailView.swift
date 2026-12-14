// Displays detailed training statistics for a selected muscle

import SwiftUI

struct MuscleGroupDetailView: View {

    let statistics: MuscleStatistics

    // Chooses a color based on the muscle training goal
    private var statusColor: Color {
        if statistics.goalMet {
            return .green
        }

        if statistics.primaryDays > 0 {
            return .orange
        }

        return .red
    }

    // Builds the interface for muscle group detail
    var body: some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                muscleHeader

                MuscleBodyView(
                    primaryMuscles: [
                        statistics.muscle.rawValue
                    ],
                    secondaryMuscles: []
                )

                trainingSummary

                trainingDatesSection(
                    title: "Direct Training Days",
                    dates: statistics.primaryDates,
                    color: .green
                )

                trainingDatesSection(
                    title: "Indirect Training Days",
                    dates: statistics.secondaryDates,
                    color: .orange
                )

                exerciseSection(
                    title: "Direct Exercises",
                    exercises: statistics.primaryExercises,
                    color: .green
                )

                exerciseSection(
                    title: "Indirect Exercises",
                    exercises: statistics.secondaryExercises,
                    color: .orange
                )
            }
            .padding()
        }
        .navigationTitle(statistics.muscle.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Muscle Header

    // Displays the selected muscle and its weekly progress
    private var muscleHeader: some View {

        VStack(alignment: .leading, spacing: 15) {

            Text(statistics.muscle.rawValue)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(
                "\(statistics.primaryDays) / \(statistics.weeklyGoal) days"
            )
            .font(.system(size: 36, weight: .bold))
            .foregroundStyle(statusColor)

            ProgressView(
                value: statistics.progress,
                total: 1
            )
            .tint(statusColor)

            if statistics.goalMet {

                Label(
                    "Weekly Goal Achieved",
                    systemImage: "checkmark.circle.fill"
                )
                .foregroundStyle(.green)

            } else {

                Text(
                    "\(statistics.remainingDays) more direct training day(s) to reach your goal."
                )
                .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Training Summary

    // Displays direct days, indirect days and direct sets
    private var trainingSummary: some View {

        HStack(spacing: 10) {

            summaryCard(
                title: "Direct Days",
                value: statistics.primaryDays,
                color: .green
            )

            summaryCard(
                title: "Indirect Days",
                value: statistics.secondaryDays,
                color: .orange
            )

            summaryCard(
                title: "Direct Sets",
                value: statistics.totalSets,
                color: .blue
            )
        }
    }

    // Displays a summary value with its label
    private func summaryCard(
        title: String,
        value: Int,
        color: Color
    ) -> some View {

        VStack(spacing: 8) {

            Text("\(value)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(color)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Training Dates

    // Displays the dates on which the muscle was trained
    private func trainingDatesSection(
        title: String,
        dates: [Date],
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text(title)
                .font(.title2)
                .fontWeight(.bold)

            if dates.isEmpty {

                Text("No training recorded.")
                    .foregroundStyle(.secondary)
                    .padding()
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .background(Color(white: 0.10))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )

            } else {

                ForEach(dates, id: \.self) { date in

                    HStack {

                        Image(systemName: "calendar")
                            .foregroundStyle(color)

                        Text(
                            date.formatted(
                                .dateTime
                                    .weekday(.wide)
                                    .month(.wide)
                                    .day()
                            )
                        )

                        Spacer()

                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(color)
                    }
                    .padding()
                    .background(Color(white: 0.10))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }
            }
        }
    }

    // MARK: - Completed Exercises

    // Lists completed exercises associated with the muscle group
    private func exerciseSection(
        title: String,
        exercises: [CompletedExercise],
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text(title)
                .font(.title2)
                .fontWeight(.bold)

            if exercises.isEmpty {

                Text("No exercises recorded.")
                    .foregroundStyle(.secondary)

            } else {

                ForEach(
                    exercises.sorted {
                        $0.completedAt > $1.completedAt
                    }
                ) { exercise in

                    HStack(spacing: 12) {

                        Image(systemName: "dumbbell.fill")
                            .foregroundStyle(color)

                        VStack(alignment: .leading, spacing: 6) {

                            Text(exercise.exerciseName)
                                .font(.headline)

                            Text(
                                exercise.completedAt.formatted(
                                    .dateTime
                                        .weekday(.abbreviated)
                                        .month(.abbreviated)
                                        .day()
                                )
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)

                            Text(
                                "\(exercise.sets) sets × \(exercise.reps) reps"
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                            if exercise.weight > 0 {

                                Text(
                                    "\(exercise.weight, specifier: "%.1f") lbs"
                                )
                                .font(.caption)
                                .foregroundStyle(.blue)
                            }
                        }

                        Spacer()
                    }
                    .padding()
                    .background(Color(white: 0.10))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }
            }
        }
    }
}
