// Displays today's entries from the original exercise log

import SwiftUI
import SwiftData

struct ExerciseListView: View {
    // Retrieves saved records from SwiftData and keeps the view updated
    @Query(sort: \Exercise.date, order: .reverse)
    private var exercises: [Exercise]

    // Filters the original exercise records to those logged today
    private var todaysExercises: [Exercise] {
        exercises.filter {
            Calendar.current.isDateInToday($0.date)
        }
    }

    // Builds the interface for exercise list
    var body: some View {
        List(todaysExercises) { exercise in
            NavigationLink {
                ExerciseDetailView(exercise: exercise)
            } label: {
                VStack(alignment: .leading, spacing: 5) {
                    Text(exercise.name)
                        .foregroundStyle(.white)

                    Text("\(exercise.muscleGroups.joined(separator: ", ")) • \(exercise.duration) min")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                        .lineLimit(2)
                }
                .padding(.vertical, 8)
            }
            .listRowBackground(Color(white: 0.10))
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Today's Exercises")
        .navigationBarTitleDisplayMode(.large)
        .overlay {
            if todaysExercises.isEmpty {
                ContentUnavailableView(
                    "No Exercises Today",
                    systemImage: "dumbbell",
                    description: Text("Add an exercise to get started.")
                )
            }
        }
    }
}