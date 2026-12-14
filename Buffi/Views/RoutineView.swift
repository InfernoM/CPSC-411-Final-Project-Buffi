// Displays saved routines and available premade templates

import SwiftUI
import SwiftData

struct RoutineView: View {

    // Retrieves saved records from SwiftData and keeps the view updated
    @Query(sort: \WorkoutRoutine.createdAt, order: .reverse)
    private var routines: [WorkoutRoutine]

    // Finds the currently active workout routine
    private var activeRoutine: WorkoutRoutine? {
        routines.first { $0.isActive }
    }

    // Returns routines that are not currently active
    private var inactiveRoutines: [WorkoutRoutine] {
        routines.filter { !$0.isActive }
    }

    // Builds the interface for routine
    var body: some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                createRoutineButton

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
                            "Create a custom routine or choose a premade routine below."
                        )
                    )

                } else if inactiveRoutines.isEmpty {

                    Text("Your active routine is shown above.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                } else {

                    ForEach(inactiveRoutines) { routine in

                        NavigationLink {

                            RoutineDetailView(
                                routine: routine
                            )

                        } label: {

                            routineCard(routine)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text("Premade Routines")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Choose a workout plan to match your fitness goals.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ForEach(PresetRoutineData.allRoutines) { preset in

                    NavigationLink {

                        PresetRoutineDetailView(
                            preset: preset
                        )

                    } label: {

                        presetCard(preset)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle("Routines")
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Create Routine Button

    // Opens the custom routine creation screen
    private var createRoutineButton: some View {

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
    }

    // MARK: - Saved Routine Card

    // Displays a saved routine and its basic information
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
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Text(routine.goal)
                .font(.subheadline)
                .foregroundStyle(.blue)

            Text(
                "\(routine.days.filter { !$0.isRestDay }.count) workout days per week"
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            if routine.isPreset {

                Label(
                    "Premade Routine",
                    systemImage: "square.stack"
                )
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Premade Routine Card

    // Displays a preview card for a premade routine
    private func presetCard(
        _ preset: PresetRoutine
    ) -> some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack(spacing: 15) {

                Image(systemName: preset.icon)
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .frame(width: 50, height: 50)
                    .background(Color.blue.opacity(0.15))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )

                VStack(alignment: .leading, spacing: 6) {

                    Text(preset.name)
                        .font(.headline)

                    Text(
                        "\(preset.workoutDays) days per week · \(preset.difficulty)"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Text(preset.goal)
                        .font(.caption)
                        .foregroundStyle(.blue)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }

            presetWeekPreview(preset)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Weekly Preview

    // Shows which weekdays contain workouts in a premade routine
    private func presetWeekPreview(
        _ preset: PresetRoutine
    ) -> some View {

        let weekdays = [2, 3, 4, 5, 6, 7, 1]
        let labels = ["M", "T", "W", "T", "F", "S", "S"]

        return HStack(spacing: 6) {

            ForEach(0..<7, id: \.self) { index in

                let day = preset.days.first {
                    $0.weekday == weekdays[index]
                }

                let isWorkoutDay =
                    !(day?.exercises.isEmpty ?? true)

                VStack(spacing: 6) {

                    Text(labels[index])
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(
                            isWorkoutDay
                                ? Color.blue
                                : Color.gray.opacity(0.25)
                        )
                        .frame(height: 5)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
