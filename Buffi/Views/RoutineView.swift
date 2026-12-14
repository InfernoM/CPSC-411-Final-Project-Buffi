import SwiftUI
import SwiftData

struct RoutineView: View {
    @Query private var routines: [WorkoutRoutine]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                if let activeRoutine = routines.first(where: {
                    $0.isActive
                }) {
                    Text("Active Routine")
                        .font(.title2)
                        .fontWeight(.bold)

                    routineCard(activeRoutine)
                }

                Text("My Routines")
                    .font(.title2)
                    .fontWeight(.bold)

                if routines.isEmpty {
                    ContentUnavailableView(
                        "No Workout Routines",
                        systemImage: "calendar",
                        description: Text(
                            "Your workout routines will appear here."
                        )
                    )
                } else {
                    ForEach(routines) { routine in
                        routineCard(routine)
                    }
                }

                Text("Premade Routines")
                    .font(.title2)
                    .fontWeight(.bold)

                presetCard(
                    name: "Push Pull Legs",
                    description: "3–6 days per week",
                    goal: "Muscle Growth"
                )

                presetCard(
                    name: "Upper / Lower",
                    description: "4 days per week",
                    goal: "Strength and Muscle Growth"
                )

                presetCard(
                    name: "Full Body",
                    description: "3 days per week",
                    goal: "Beginner Friendly"
                )

                presetCard(
                    name: "Bro Split",
                    description: "5 days per week",
                    goal: "Individual Muscle Focus"
                )
            }
            .padding()
        }
        .navigationTitle("Routines")
        .background(Color.black.ignoresSafeArea())
    }

    private func routineCard(
        _ routine: WorkoutRoutine
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(routine.name)
                    .font(.headline)

                Spacer()

                if routine.isActive {
                    Text("Active")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            Text(routine.routineDescription)
                .foregroundStyle(.secondary)

            Text("\(routine.days.count) scheduled days")
                .font(.subheadline)
                .foregroundStyle(.blue)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func presetCard(
        name: String,
        description: String,
        goal: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .font(.headline)

            Text(description)
                .foregroundStyle(.secondary)

            Text(goal)
                .font(.caption)
                .foregroundStyle(.blue)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
