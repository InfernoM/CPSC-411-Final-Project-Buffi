// Lets users update the information for an existing routine

import SwiftUI
import SwiftData

struct EditRoutineView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let routine: WorkoutRoutine

    @State private var name = ""
    @State private var routineDescription = ""
    @State private var goal = ""
    @State private var difficulty = ""
    @State private var showError = false

    private let goals = [
        "General Fitness",
        "Muscle Growth",
        "Strength",
        "Weight Loss",
        "Endurance"
    ]

    private let difficulties = [
        "Beginner",
        "Intermediate",
        "Advanced"
    ]

    // Builds the interface for edit routine
    var body: some View {
        Form {
            // Groups the controls or information for routine information
            Section("Routine Information") {
                TextField("Routine Name", text: $name)

                TextField(
                    "Description",
                    text: $routineDescription,
                    axis: .vertical
                )
                .lineLimit(3...5)
            }

            // Groups the controls or information for training preferences
            Section("Training Preferences") {
                Picker("Goal", selection: $goal) {
                    ForEach(goals, id: \.self) {
                        Text($0)
                    }
                }

                Picker("Difficulty", selection: $difficulty) {
                    ForEach(difficulties, id: \.self) {
                        Text($0)
                    }
                }
            }

            Section {
                Button {
                    saveChanges()
                } label: {
                    Text("Save Changes")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .disabled(
                    name.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )
            }
        }
        .navigationTitle("Edit Routine")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            name = routine.name
            routineDescription = routine.routineDescription

            goal = goals.contains(routine.goal)
                ? routine.goal
                : "General Fitness"

            difficulty = difficulties.contains(routine.difficulty)
                ? routine.difficulty
                : "Beginner"
        }
        .alert("Unable to Save Changes", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please try again.")
        }
    }

    // Saves changes to persistent storage and handles errors
    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // Checks that the required values are available before continuing
        guard !trimmedName.isEmpty else {
            return
        }

        routine.name = trimmedName
        routine.routineDescription = routineDescription
        routine.goal = goal
        routine.difficulty = difficulty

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
}
