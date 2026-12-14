import SwiftUI

struct DailyExerciseRow: View {

    let scheduled: ScheduledExercise
    let isCompleted: Bool

    private var isCardio: Bool {
        scheduled.exercise?.isCardio == true
    }

    var body: some View {

        HStack(spacing: 15) {

            Image(systemName:
                isCompleted
                    ? "checkmark.circle.fill"
                    : isCardio
                        ? "figure.run"
                        : "dumbbell.fill"
            )
            .font(.title2)
            .foregroundStyle(
                isCompleted
                    ? Color.green
                    : isCardio
                        ? Color.orange
                        : Color.blue
            )
            .frame(width: 40)

            VStack(alignment: .leading, spacing: 6) {

                Text(
                    scheduled.exercise?.name
                        ?? "Unknown Exercise"
                )
                .font(.headline)

                if isCardio {

                    Text("\(scheduled.duration) minutes")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                } else {

                    Text(
                        "\(scheduled.sets) sets × \(scheduled.reps) reps"
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    if scheduled.weight > 0 {
                        Text(
                            "\(scheduled.weight, specifier: "%.1f") lbs"
                        )
                        .font(.caption)
                        .foregroundStyle(.blue)
                    }
                }

                if !scheduled.notes.isEmpty {
                    Text(scheduled.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if isCompleted {
                    Label(
                        "Done",
                        systemImage: "checkmark"
                    )
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.green)
                }
            }

            Spacer()
        }
        .padding(.vertical, 10)
        .animation(.easeInOut, value: isCompleted)
        .accessibilityValue(
            isCompleted ? "Completed" : "Not completed"
        )
    }
}
