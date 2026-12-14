import SwiftUI
import SwiftData

struct CreateRoutineView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var routines: [WorkoutRoutine]

    @State private var name = ""
    @State private var routineDescription = ""
    @State private var goal = "General Fitness"
    @State private var difficulty = "Beginner"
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
                    "Description (Optional)",
                    text: $routineDescription,
                    axis: .vertical
                )
                .lineLimit(3...5)
            }

            Section("Training Preferences") {
                Picker("Goal", selection: $goal) {
                    ForEach(goals, id: \.self) { goal in
                        Text(goal)
                    }
                }

                Picker("Difficulty", selection: $difficulty) {
                    ForEach(difficulties, id: \.self) { difficulty in
                        Text(difficulty)
                    }
                }
            }

            Section {
                Button {
                    createRoutine()
                } label: {
                    Text("Create Routine")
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
        .navigationTitle("New Routine")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .alert("Unable to Create Routine", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your routine could not be saved. Please try again.")
        }
    }

    private func createRoutine() {
        let trimmedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedName.isEmpty else {
            return
        }

        let routine = WorkoutRoutine(
            name: trimmedName,
            routineDescription: routineDescription,
            goal: goal,
            difficulty: difficulty,
            isPreset: false,
            isActive: !routines.contains { $0.isActive }
        )

        modelContext.insert(routine)

        for weekday in 1...7 {
            let day = WorkoutDay(weekday: weekday)

            modelContext.insert(day)
            day.routine = routine
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            showError = true
        }
    }
}
