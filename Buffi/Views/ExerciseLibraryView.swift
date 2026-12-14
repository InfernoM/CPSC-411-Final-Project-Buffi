// Displays the searchable and filterable exercise library

import SwiftUI
import SwiftData

struct ExerciseLibraryView: View {

    // Retrieves saved records from SwiftData and keeps the view updated
    @Query(sort: \ExerciseDefinition.name)
    private var exercises: [ExerciseDefinition]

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
                exercise.name.localizedCaseInsensitiveContains(searchText) ||
                exercise.equipment.localizedCaseInsensitiveContains(searchText) ||
                exercise.primaryMuscles.joined(separator: ", ")
                    .localizedCaseInsensitiveContains(searchText) ||
                exercise.secondaryMuscles.joined(separator: ", ")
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

    // Builds the interface for exercise library
    var body: some View {
        VStack(spacing: 12) {

            filterBar

            HStack {
                Text("\(filteredExercises.count) exercises")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding(.horizontal)

            List {
                ForEach(filteredExercises) { exercise in

                    NavigationLink {
                        ExerciseDefinitionDetailView(
                            exercise: exercise
                        )
                    } label: {
                        exerciseRow(exercise)
                    }
                    .listRowBackground(Color(white: 0.10))
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .overlay {
                if filteredExercises.isEmpty {
                    ContentUnavailableView(
                        "No Exercises Found",
                        systemImage: "magnifyingglass",
                        description: Text(
                            "Try a different search or muscle group."
                        )
                    )
                }
            }
        }
        .navigationTitle("Exercises")
        .searchable(
            text: $searchText,
            prompt: "Search exercises"
        )
        .background(Color.black.ignoresSafeArea())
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
                            .fontWeight(.medium)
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

    // Displays the exercise information in a list row
    private func exerciseRow(
        _ exercise: ExerciseDefinition
    ) -> some View {

        HStack(spacing: 15) {

            Image(systemName:
                exercise.isCardio
                ? "figure.run"
                : "dumbbell.fill"
            )
            .font(.title2)
            .foregroundStyle(.blue)
            .frame(width: 45, height: 45)
            .background(Color(white: 0.16))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 5) {

                Text(exercise.name)
                    .font(.headline)

                Text(
                    exercise.isCardio
                    ? "Cardio"
                    : exercise.primaryMuscles.joined(separator: ", ")
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)

                Text(exercise.equipment)
                    .font(.caption)
                    .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 6)
    }
}
