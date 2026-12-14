import SwiftUI
import SwiftData

struct DailyWorkoutEditorView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var workout: DailyWorkout

    @State private var showExercisePicker = false
    @State private var showResetConfirmation = false
    @State private var showError = false

    private var sortedExercises: [ScheduledExercise] {
        workout.exercises.sorted {
            $0.order < $1.order
        }
    }

    var body: some View {

        List {

            Section {

                Label(
                    workout.date.formatted(
                        .dateTime.weekday(.wide)
                            .month(.wide)
                            .day()
                            .year()
                    ),
                    systemImage: "calendar"
                )
                .foregroundStyle(.blue)

                Text("Changes apply only to this date and will not affect your weekly routine.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

            } header: {
                Text("Selected Date")
            }

            Section("Workout Information") {

                TextField(
                    "Workout Name",
                    text: $workout.name
                )

                HStack {

                    Text("Day Type")

                    Spacer()

                    Text(workout.displayName)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Exercises") {

                if sortedExercises.isEmpty {

                    ContentUnavailableView(
                        "Rest Day",
                        systemImage: "moon.stars.fill",
                        description: Text(
                            "Add exercises to create a workout for this date."
                        )
                    )
                }

                ForEach(sortedExercises) { scheduled in

                    NavigationLink {

                        ScheduledExerciseEditorView(
                            dailyWorkout: workout,
                            exercise: scheduled.exercise,
                            scheduledExercise: scheduled
                        )

                    } label: {

                        exerciseRow(scheduled)
                    }
                }
                .onDelete(perform: deleteExercises)
                .onMove(perform: moveExercises)

                Button {

                    showExercisePicker = true

                } label: {

                    Label(
                        "Add Exercise",
                        systemImage: "plus.circle.fill"
                    )
                }
            }

            Section {

                Button(role: .destructive) {

                    showResetConfirmation = true

                } label: {

                    Label(
                        "Reset to Routine",
                        systemImage: "arrow.counterclockwise"
                    )
                }

            } footer: {

                Text("Restores the repeating workout plan for this date. Previously completed exercise history will be preserved.")
            }
        }
        .navigationTitle("Edit Workout")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .toolbar {

            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }

            ToolbarItem(placement: .topBarTrailing) {

                Button("Done") {

                    if saveChanges() {
                        dismiss()
                    }
                }
                .fontWeight(.semibold)
            }
        }
        .sheet(isPresented: $showExercisePicker) {

            NavigationStack {

                ExercisePickerView(
                    dailyWorkout: workout
                )
            }
        }
        .onChange(of: workout.name) { _, _ in
            _ = saveChanges()
        }
        .alert(
            "Reset Workout?",
            isPresented: $showResetConfirmation
        ) {

            Button("Cancel", role: .cancel) {}

            Button("Reset", role: .destructive) {
                resetWorkout()
            }

        } message: {

            Text("All custom changes for this date will be removed. Your completed exercise history will not be deleted.")
        }
        .alert(
            "Unable to Save Changes",
            isPresented: $showError
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text("Please try again.")
        }
    }

    // MARK: - Exercise Row

    private func exerciseRow(
        _ scheduled: ScheduledExercise
    ) -> some View {

        HStack(spacing: 12) {

            Image(systemName:
                scheduled.exercise?.isCardio == true
                    ? "figure.run"
                    : "dumbbell.fill"
            )
            .foregroundStyle(.blue)
            .frame(width: 35)

            VStack(alignment: .leading, spacing: 6) {

                Text(
                    scheduled.exercise?.name
                        ?? "Unknown Exercise"
                )
                .font(.headline)

                if scheduled.exercise?.isCardio == true {

                    Text("\(scheduled.duration) minutes")
                        .foregroundStyle(.secondary)

                } else {

                    Text(
                        "\(scheduled.sets) sets × \(scheduled.reps) reps"
                    )
                    .foregroundStyle(.secondary)

                    if scheduled.weight > 0 {

                        Text(
                            "\(scheduled.weight, specifier: "%.1f") lbs"
                        )
                        .font(.caption)
                        .foregroundStyle(.blue)
                    }
                }
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - Delete Exercises

    private func deleteExercises(
        at offsets: IndexSet
    ) {

        let exercises = sortedExercises

        for index in offsets {
            modelContext.delete(exercises[index])
        }

        _ = saveChanges()
    }

    // MARK: - Reorder Exercises

    private func moveExercises(
        from source: IndexSet,
        to destination: Int
    ) {

        var exercises = sortedExercises

        exercises.move(
            fromOffsets: source,
            toOffset: destination
        )

        for (index, exercise) in exercises.enumerated() {
            exercise.order = index
        }

        _ = saveChanges()
    }

    // MARK: - Reset Workout

    private func resetWorkout() {

        do {

            try DailyWorkoutService.resetWorkout(
                workout,
                context: modelContext
            )

            dismiss()

        } catch {

            showError = true
        }
    }

    // MARK: - Save Changes

    @discardableResult
    private func saveChanges() -> Bool {

        do {

            try modelContext.save()
            return true

        } catch {

            modelContext.rollback()
            showError = true
            return false
        }
    }
}
