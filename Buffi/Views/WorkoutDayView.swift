import SwiftUI
import SwiftData

struct WorkoutDayView: View {
    @Environment(\.modelContext) private var modelContext

    @Bindable var day: WorkoutDay

    @State private var showExercisePicker = false
    @State private var showError = false

    private var sortedExercises: [ScheduledExercise] {
        day.exercises.sorted {
            $0.order < $1.order
        }
    }

    var body: some View {
        List {
            Section("Workout Information") {
                TextField(
                    "Workout Name (e.g. Push Day)",
                    text: $day.name
                )

                HStack {
                    Text("Day Type")

                    Spacer()

                    Text(day.displayName)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Scheduled Exercises") {
                if sortedExercises.isEmpty {
                    ContentUnavailableView(
                        "No Exercises",
                        systemImage: "dumbbell",
                        description: Text(
                            "Add exercises to plan your workout."
                        )
                    )
                }

                ForEach(sortedExercises) { scheduled in
                    NavigationLink {
                        ScheduledExerciseEditorView(
                            day: day,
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
        }
        .navigationTitle(day.dayName)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
        .sheet(isPresented: $showExercisePicker) {
            NavigationStack {
                ExercisePickerView(day: day)
            }
        }
        .onChange(of: day.name) { _, _ in
            saveChanges()
        }
        .alert("Unable to Save Changes", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please try again.")
        }
    }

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

            VStack(alignment: .leading, spacing: 5) {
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

    private func deleteExercises(at offsets: IndexSet) {
        let exercises = sortedExercises

        for index in offsets {
            modelContext.delete(exercises[index])
        }

        saveChanges()
    }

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

        saveChanges()
    }

    private func saveChanges() {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            showError = true
        }
    }
}
