// Displays and manages a saved routine and its weekly schedule

import SwiftUI
import SwiftData

struct RoutineDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Retrieves saved records from SwiftData and keeps the view updated
    @Query private var routines: [WorkoutRoutine]

    let routine: WorkoutRoutine

    @State private var showError = false
    @State private var showDeleteConfirmation = false

    // Sorts the workout days from Monday through Sunday
    private var sortedDays: [WorkoutDay] {
        routine.days.sorted {
            (($0.weekday + 5) % 7) <
            (($1.weekday + 5) % 7)
        }
    }

    // Counts days with scheduled exercises
    private var workoutDays: Int {
        routine.days.filter {
            !$0.isRestDay
        }.count
    }

    // Counts workout days that are not cardio-only days
    private var strengthDays: Int {
        routine.days.filter {
            !$0.isRestDay && !$0.isCardioDay
        }.count
    }

    // Counts days containing only cardio exercises
    private var cardioDays: Int {
        routine.days.filter {
            $0.isCardioDay
        }.count
    }

    // Counts the rest days in the routine
    private var restDays: Int {
        routine.days.filter {
            $0.isRestDay
        }.count
    }

    // Builds the interface for routine detail
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                routineInformation

                weeklySummary

                activationButton

                Text("Weekly Schedule")
                    .font(.title2)
                    .fontWeight(.bold)

                ForEach(sortedDays) { day in
                    NavigationLink {
                        WorkoutDayView(day: day)
                    } label: {
                        dayCard(day)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle(routine.name)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    NavigationLink {
                        EditRoutineView(routine: routine)
                    } label: {
                        Label(
                            "Edit Routine",
                            systemImage: "pencil"
                        )
                    }

                    if routine.isActive {
                        Button {
                            deactivateRoutine()
                        } label: {
                            Label(
                                "Deactivate Routine",
                                systemImage: "pause.circle"
                            )
                        }
                    }

                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label(
                            "Delete Routine",
                            systemImage: "trash"
                        )
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title2)
                }
            }
        }
        .alert(
            "Delete Routine?",
            isPresented: $showDeleteConfirmation
        ) {
            Button("Cancel", role: .cancel) {}

            Button("Delete", role: .destructive) {
                deleteRoutine()
            }
        } message: {
            Text("This will permanently delete the routine and its scheduled exercises. Your completed workout history will not be deleted.")
        }
        .alert("Unable to Save Changes", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please try again.")
        }
    }

    // Displays the routine description, goal and difficulty
    private var routineInformation: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(routine.name)
                .font(.largeTitle)
                .fontWeight(.bold)

            if !routine.routineDescription.isEmpty {
                Text(routine.routineDescription)
                    .foregroundStyle(.secondary)
            }

            Label(
                routine.goal,
                systemImage: "target"
            )
            .foregroundStyle(.blue)

            Label(
                routine.difficulty,
                systemImage: "chart.bar.fill"
            )
            .foregroundStyle(.secondary)

            Label(
                "\(workoutDays) workout days per week",
                systemImage: "calendar"
            )
            .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // Displays summary counts for the week
    private var weeklySummary: some View {
        HStack(spacing: 10) {
            summaryCard(
                title: "Strength",
                count: strengthDays,
                icon: "dumbbell.fill",
                color: .blue
            )

            summaryCard(
                title: "Cardio",
                count: cardioDays,
                icon: "figure.run",
                color: .orange
            )

            summaryCard(
                title: "Rest",
                count: restDays,
                icon: "moon.fill",
                color: .gray
            )
        }
    }

    // Displays a summary value with its label
    private func summaryCard(
        title: String,
        count: Int,
        icon: String,
        color: Color
    ) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // Displays the button for activating the routine
    private var activationButton: some View {
        Button {
            activateRoutine()
        } label: {
            Label(
                routine.isActive
                    ? "Active Routine"
                    : "Activate Routine",
                systemImage: routine.isActive
                    ? "checkmark.circle.fill"
                    : "play.circle.fill"
            )
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                routine.isActive ? Color.green : Color.blue
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(routine.isActive)
    }

    // Displays a workout day and its scheduled exercises or summary
    private func dayCard(_ day: WorkoutDay) -> some View {
        HStack(spacing: 15) {
            Image(systemName:
                day.isRestDay
                    ? "moon.stars.fill"
                    : day.isCardioDay
                        ? "figure.run"
                        : "dumbbell.fill"
            )
            .font(.title2)
            .foregroundStyle(
                day.isRestDay
                    ? Color.gray
                    : day.isCardioDay
                        ? Color.orange
                        : Color.blue
            )
            .frame(width: 45)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(day.dayName)
                        .font(.headline)

                    if day.weekday == Calendar.current.component(
                        .weekday,
                        from: Date()
                    ) {
                        Text("Today")
                            .font(.caption2)
                            .foregroundStyle(.blue)
                    }
                }

                Text(day.displayName)
                    .foregroundStyle(.secondary)

                Text(
                    day.isRestDay
                        ? "No exercises scheduled"
                        : "\(day.exercises.count) exercises"
                )
                .font(.caption)
                .foregroundStyle(.blue)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // Activates the selected routine and deactivates the others
    private func activateRoutine() {
        // Processes each item in the collection
        for savedRoutine in routines {
            savedRoutine.isActive =
                savedRoutine.id == routine.id
        }

        saveChanges()
    }

    // Deactivates the current routine and saves the change
    private func deactivateRoutine() {
        routine.isActive = false
        saveChanges()
    }

    // Deletes the routine and returns to the previous screen
    private func deleteRoutine() {
        modelContext.delete(routine)

        // Attempts the operation and handles any errors
        do {
            // Persists the changes to the database
            try modelContext.save()
            dismiss()
        } catch {
            // Reverts unsaved changes after an error
            modelContext.rollback()
            showError = true
        }
    }

    // Saves changes to persistent storage and handles errors
    private func saveChanges() {
        // Attempts the operation and handles any errors
        do {
            // Persists the changes to the database
            try modelContext.save()
        } catch {
            // Reverts unsaved changes after an error
            modelContext.rollback()
            showError = true
        }
    }
}
