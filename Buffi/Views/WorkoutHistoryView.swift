import SwiftUI

struct WorkoutHistoryView: View {

    let records: [CompletedExercise]

    private var calendar: Calendar {
        Calendar.current
    }

    private var groupedRecords: [Date: [CompletedExercise]] {

        Dictionary(grouping: records) {
            calendar.startOfDay(for: $0.completedAt)
        }
    }

    private var trainingDates: [Date] {
        groupedRecords.keys.sorted(by: >)
    }

    var body: some View {

        List {

            if records.isEmpty {

                ContentUnavailableView(
                    "No Workout History",
                    systemImage: "clock",
                    description: Text(
                        "Complete exercises to build your workout history."
                    )
                )
                .listRowBackground(Color.clear)

            } else {

                ForEach(trainingDates, id: \.self) { date in

                    Section {

                        ForEach(
                            (groupedRecords[date] ?? [])
                                .sorted {
                                    $0.completedAt > $1.completedAt
                                }
                        ) { exercise in

                            historyRow(exercise)
                                .listRowBackground(
                                    Color(white: 0.10)
                                )
                        }

                    } header: {

                        VStack(alignment: .leading, spacing: 5) {

                            Text(
                                date.formatted(
                                    .dateTime
                                        .weekday(.wide)
                                        .month(.wide)
                                        .day()
                                )
                            )
                            .font(.headline)

                            Text(
                                "\(groupedRecords[date]?.count ?? 0) exercises completed"
                            )
                            .font(.caption)
                        }
                        .textCase(nil)
                    }
                }
            }
        }
        .navigationTitle("Workout History")
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
    }

    private func historyRow(
        _ exercise: CompletedExercise
    ) -> some View {

        HStack(spacing: 15) {

            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(.green)

            VStack(alignment: .leading, spacing: 6) {

                Text(exercise.exerciseName)
                    .font(.headline)

                if let session = exercise.session {

                    Text(session.workoutName)
                        .font(.caption)
                        .foregroundStyle(.blue)
                }

                if exercise.category == "Cardio" {

                    Text("\(exercise.duration) minutes")
                        .foregroundStyle(.secondary)

                } else {

                    Text(
                        "\(exercise.sets) sets × \(exercise.reps) reps"
                    )
                    .foregroundStyle(.secondary)

                    if exercise.weight > 0 {

                        Text(
                            "\(exercise.weight, specifier: "%.1f") lbs"
                        )
                        .font(.caption)
                        .foregroundStyle(.blue)
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, 6)
    }
}
