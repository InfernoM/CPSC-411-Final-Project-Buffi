import SwiftUI
import SwiftData

struct ScheduledExerciseEditorView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var day: WorkoutDay? = nil
    var dailyWorkout: DailyWorkout? = nil

    let exercise: ExerciseDefinition?

    var scheduledExercise: ScheduledExercise? = nil
    var onSaved: (() -> Void)? = nil

    @State private var sets = 3
    @State private var reps = 10
    @State private var weight = 0.0
    @State private var duration = 30
    @State private var notes = ""
    @State private var showError = false

    private var targetName: String {

        if let dailyWorkout = dailyWorkout {

            return dailyWorkout.date.formatted(
                .dateTime.month(.abbreviated).day()
            )
        }

        return day?.dayName ?? "Workout"
    }

    private var targetExercises: [ScheduledExercise] {

        if let dailyWorkout = dailyWorkout {
            return dailyWorkout.exercises
        }

        return day?.exercises ?? []
    }

    var body: some View {

        Form {

            Section("Exercise") {

                Text(exercise?.name ?? "Unknown Exercise")
                    .font(.headline)

                if let exercise = exercise {

                    if !exercise.isCardio {

                        Text(
                            exercise.primaryMuscles
                                .joined(separator: ", ")
                        )
                        .foregroundStyle(.secondary)
                    }

                    Text(exercise.equipment)
                        .font(.subheadline)
                        .foregroundStyle(.blue)

                    NavigationLink("View Exercise Details") {

                        ExerciseDefinitionDetailView(
                            exercise: exercise
                        )
                    }
                }
            }

            if let dailyWorkout = dailyWorkout {

                Section("Selected Date") {

                    Label(
                        dailyWorkout.date.formatted(
                            .dateTime.weekday(.wide)
                                .month(.wide)
                                .day()
                        ),
                        systemImage: "calendar"
                    )
                    .foregroundStyle(.blue)

                    Text("Changes apply only to this date.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if exercise?.isCardio == true {

                Section("Cardio Configuration") {

                    Stepper(
                        "Duration: \(duration) minutes",
                        value: $duration,
                        in: 1...300
                    )
                }

            } else {

                Section("Strength Configuration") {

                    Stepper(
                        "Sets: \(sets)",
                        value: $sets,
                        in: 1...30
                    )

                    Stepper(
                        "Reps: \(reps)",
                        value: $reps,
                        in: 1...100
                    )

                    HStack {

                        Text("Weight (lbs)")

                        Spacer()

                        TextField(
                            "0",
                            value: $weight,
                            format: .number
                        )
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                    }
                }
            }

            Section("Notes") {

                TextField(
                    "Optional exercise notes",
                    text: $notes,
                    axis: .vertical
                )
                .lineLimit(3...5)
            }

            Section {

                Button {

                    saveExercise()

                } label: {

                    Text(
                        scheduledExercise == nil
                            ? "Add to \(targetName)"
                            : "Save Changes"
                    )
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                }
                .disabled(
                    exercise == nil ||
                    !weight.isFinite ||
                    weight < 0 ||
                    (day == nil && dailyWorkout == nil)
                )
            }
        }
        .navigationTitle(
            scheduledExercise == nil
                ? "Configure Exercise"
                : "Edit Exercise"
        )
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .onAppear {

            if let scheduled = scheduledExercise {

                sets = max(1, scheduled.sets)
                reps = max(1, scheduled.reps)
                weight = scheduled.weight
                duration = max(1, scheduled.duration)
                notes = scheduled.notes
            }
        }
        .alert(
            "Unable to Save Exercise",
            isPresented: $showError
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text("Please try again.")
        }
    }

    // MARK: - Save Exercise

    private func saveExercise() {

        guard let exercise = exercise,
              weight.isFinite,
              weight >= 0,
              (day != nil) != (dailyWorkout != nil) else {
            return
        }

        let isCardio = exercise.isCardio

        if let scheduled = scheduledExercise {

            scheduled.sets = isCardio ? 0 : sets
            scheduled.reps = isCardio ? 0 : reps
            scheduled.weight = isCardio ? 0 : weight
            scheduled.duration = isCardio ? duration : 0
            scheduled.notes = notes

        } else {

            let nextOrder =
                (targetExercises.map { $0.order }.max() ?? -1) + 1

            let scheduled = ScheduledExercise(
                exercise: exercise,
                sets: isCardio ? 0 : sets,
                reps: isCardio ? 0 : reps,
                weight: isCardio ? 0 : weight,
                duration: isCardio ? duration : 0,
                notes: notes,
                order: nextOrder
            )

            modelContext.insert(scheduled)

            if let dailyWorkout = dailyWorkout {

                scheduled.dailyWorkout = dailyWorkout

            } else if let day = day {

                scheduled.workoutDay = day
            }
        }

        do {

            try modelContext.save()

            if let onSaved = onSaved {

                onSaved()

            } else {

                dismiss()
            }

        } catch {

            modelContext.rollback()
            showError = true
        }
    }
}
