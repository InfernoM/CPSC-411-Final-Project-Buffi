import SwiftUI
import SwiftData

struct RoutineView: View {
    @Query(sort: \WorkoutRoutine.createdAt, order: .reverse)
    private var routines: [WorkoutRoutine]

    private var activeRoutine: WorkoutRoutine? {
        routines.first { $0.isActive }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                NavigationLink {
                    CreateRoutineView()
                } label: {
                    Label(
                        "Create Custom Routine",
                        systemImage: "plus.circle.fill"
                    )
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }

                if let activeRoutine = activeRoutine {
                    Text("Active Routine")
                        .font(.title2)
                        .fontWeight(.bold)

                    NavigationLink {
                        RoutineDetailView(
                            routine: activeRoutine
                        )
                    } label: {
                        routineCard(activeRoutine)
                    }
                    .buttonStyle(.plain)
                }

                Text("My Routines")
                    .font(.title2)
                    .fontWeight(.bold)

                if routines.isEmpty {
                    ContentUnavailableView(
                        "No Workout Routines",
                        systemImage: "calendar",
                        description: Text(
                            "Create your first workout routine."
                        )
                    )
                } else {
                    ForEach(routines) { routine in
                        NavigationLink {
                            RoutineDetailView(routine: routine)
                        } label: {
                            routineCard(routine)
                        }
                        .buttonStyle(.plain)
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
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(routine.name)
                    .font(.headline)

                Spacer()

                if routine.isActive {
                    Label(
                        "Active",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.green)
                }

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }

            if !routine.routineDescription.isEmpty {
                Text(routine.routineDescription)
                    .foregroundStyle(.secondary)
            }

            Text(routine.goal)
                .font(.subheadline)
                .foregroundStyle(.blue)

            Text(
                "\(routine.days.filter { !$0.isRestDay }.count) workout days per week"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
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

            Text("Coming Soon")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
