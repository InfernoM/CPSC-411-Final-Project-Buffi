import SwiftUI
import SwiftData

struct ExerciseLibraryView: View {
    @Query(sort: \ExerciseDefinition.name)
    private var exercises: [ExerciseDefinition]

    @State private var searchText = ""

    private var filteredExercises: [ExerciseDefinition] {
        if searchText.isEmpty {
            return exercises
        }

        return exercises.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.primaryMuscles.joined(separator: ", ")
                .localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List {
            ForEach(filteredExercises) { exercise in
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
                            exercise.primaryMuscles
                                .joined(separator: ", ")
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(.vertical, 8)
                .listRowBackground(Color(white: 0.10))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Exercises")
        .searchable(
            text: $searchText,
            prompt: "Search exercises"
        )
        .overlay {
            if exercises.isEmpty {
                ContentUnavailableView(
                    "Exercise Library Empty",
                    systemImage: "dumbbell",
                    description: Text(
                        "Available exercises will appear here."
                    )
                )
            } else if filteredExercises.isEmpty {
                ContentUnavailableView.search(text: searchText)
            }
        }
    }
}
