// Lets users select an exercise to add to a workout

import SwiftUI
import SwiftData

struct ExercisePickerView: View {

    @Environment(\.dismiss) private var dismiss

    // Retrieves saved records from SwiftData and keeps the view updated
    @Query(sort: \ExerciseDefinition.name)
    private var exercises: [ExerciseDefinition]

    var day: WorkoutDay? = nil
    var dailyWorkout: DailyWorkout? = nil

    @State private var searchText = ""
    @State private var selectedFilter = "All"

    // Builds the list of available exercise filters
    private var filters: [String] {

        ["All"] +
        MuscleGroup.allCases.map { $0.rawValue } +
        ["Cardio"]
    }

    // Filters the exercise library using the search text and selected category
    private var filteredExercises: [ExerciseDefinition] {

        exercises.filter { exercise in

            let matchesSearch =
                searchText.isEmpty ||
                exercise.name.localizedCaseInsensitiveContains(
                    searchText
                ) ||
                exercise.primaryMuscles
                    .joined(separator: ", ")
                    .localizedCaseInsensitiveContains(searchText) ||
                exercise.equipment
                    .localizedCaseInsensitiveContains(searchText)

            let matchesFilter: Bool

            if selectedFilter == "All" {

                matchesFilter = true

            } else if selectedFilter == "Cardio" {

                matchesFilter = exercise.isCardio

            } else {

                matchesFilter =
                    exercise.primaryMuscles.contains(selectedFilter)
            }

            return matchesSearch && matchesFilter
        }
    }

    // Builds the interface for exercise picker
    var body: some View {

        VStack(spacing: 12) {

            filterBar

            List(filteredExercises) { exercise in

                NavigationLink {

                    ScheduledExerciseEditorView(
                        day: day,
                        dailyWorkout: dailyWorkout,
                        exercise: exercise,
                        onSaved: {
                            dismiss()
                        }
                    )

                } label: {

                    HStack(spacing: 15) {

                        Image(systemName:
                            exercise.isCardio
                                ? "figure.run"
                                : "dumbbell.fill"
                        )
                        .font(.title2)
                        .foregroundStyle(.blue)
                        .frame(width: 40)

                        VStack(alignment: .leading, spacing: 5) {

                            Text(exercise.name)
                                .font(.headline)

                            Text(
                                exercise.isCardio
                                    ? "Cardio"
                                    : exercise.primaryMuscles
                                        .joined(separator: ", ")
                            )
                            .foregroundStyle(.secondary)

                            Text(exercise.equipment)
                                .font(.caption)
                                .foregroundStyle(.blue)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .overlay {

                if filteredExercises.isEmpty {

                    ContentUnavailableView(
                        "No Exercises Found",
                        systemImage: "magnifyingglass"
                    )
                }
            }
        }
        .navigationTitle("Add Exercise")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(
            text: $searchText,
            prompt: "Search exercises"
        )
        .background(Color.black.ignoresSafeArea())
        .toolbar {

            ToolbarItem(placement: .cancellationAction) {

                Button("Cancel") {
                    dismiss()
                }
            }
        }
    }

    // Displays the scrollable muscle group filter buttons
    private var filterBar: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 8) {

                ForEach(filters, id: \.self) { filter in

                    Button {

                        selectedFilter = filter

                    } label: {

                        Text(filter)
                            .font(.subheadline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .foregroundStyle(
                                selectedFilter == filter
                                    ? Color.white
                                    : Color.secondary
                            )
                            .background(
                                selectedFilter == filter
                                    ? Color.blue
                                    : Color(white: 0.12)
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }
}
