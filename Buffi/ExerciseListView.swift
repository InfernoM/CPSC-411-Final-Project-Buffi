import SwiftUI

struct ExerciseListView: View {
    @EnvironmentObject private var store: ExerciseStore

    var body: some View {
        List(store.getTodaysExercises()) { exercise in
            NavigationLink {
                ExerciseDetailView(exercise: exercise)
            } label: {
                VStack(alignment: .leading, spacing: 5) {
                    Text(exercise.name).foregroundStyle(.white)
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
    }
}
