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

    var body: some View {
        Form {
            Section("Routine Information") {
                TextField("Routine Name", text: $name)

                TextField(
                    "Description",
                    text: $routineDescription,
                    axis: .vertical
                )
                .lineLimit(3...5)
            }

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

    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedName.isEmpty else {
            return
        }

        routine.name = trimmedName
        routine.routineDescription = routineDescription
        routine.goal = goal
        routine.difficulty = difficulty

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            showError = true
        }
    }
}
