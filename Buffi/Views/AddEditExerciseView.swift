// Provides the original exercise logging form

import SwiftUI
import SwiftData

struct AddEditExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var duration = ""
    @State private var muscleGroups = ""
    @State private var showInvalidInput = false
    @State private var showSaved = false
    @State private var showSaveError = false
    @State private var savedName = ""

    // Builds the interface for add edit exercise
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                TextField("Exercise Name", text: $name)
                    .modifier(ExerciseFieldStyle())

                TextField("Duration (minutes)", text: $duration)
                    .keyboardType(.numberPad)
                    .modifier(ExerciseFieldStyle())

                TextField("Muscle Groups (comma separated)", text: $muscleGroups)
                    .modifier(ExerciseFieldStyle())

                Button(action: saveExercise) {
                    Text("Save Exercise")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.blue, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Add Exercise")
        .navigationBarTitleDisplayMode(.large)

        .alert("Invalid Input", isPresented: $showInvalidInput) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please enter an exercise name, a valid duration, and at least one muscle group.")
        }

        .alert("Exercise Saved", isPresented: $showSaved) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("\(savedName) has been added to today's exercises.")
        }

        .alert("Save Failed", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The exercise could not be saved. Please try again.")
        }
    }

    // Validates and saves the exercise information
    private func saveExercise() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        let groups = muscleGroups.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        // Checks that the required values are available before continuing
        guard !trimmedName.isEmpty,
              let minutes = Int(duration),
              minutes > 0,
              !groups.isEmpty else {
            showInvalidInput = true
            return
        }

        let exercise = Exercise(
            name: trimmedName,
            duration: minutes,
            muscleGroups: groups,
            date: Date()
        )

        modelContext.insert(exercise)

        // Attempts the operation and handles any errors
        do {
            // Persists the changes to the database
            try modelContext.save()
            savedName = trimmedName
            showSaved = true
        } catch {
            modelContext.delete(exercise)
            showSaveError = true
        }
    }
}

private struct ExerciseFieldStyle: ViewModifier {
    // Builds the interface for add edit exercise
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .frame(minHeight: 50)
            .background(Color(white: 0.12), in: RoundedRectangle(cornerRadius: 6))
            .foregroundStyle(.white)
    }
}