import SwiftUI
import SwiftData

struct RoutineDetailView: View {
    @Environment(\.modelContext) private var modelContext

    @Query private var routines: [WorkoutRoutine]

    let routine: WorkoutRoutine

    @State private var showError = false

    private var sortedDays: [WorkoutDay] {
        routine.days.sorted {
            (($0.weekday + 5) % 7) <
            (($1.weekday + 5) % 7)
        }
    }

    private var workoutDays: Int {
        routine.days.filter {
            !$0.isRestDay
        }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                routineInformation

                activationButton

                Text("Weekly Schedule")
                    .font(.title2)
                    .fontWeight(.bold)

                ForEach(sortedDays) { day in
                    NavigationLink {
                        WorkoutDayView(day: day)
                    } label: {
                        dayCard(day)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle(routine.name)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
        .alert("Unable to Activate Routine", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please try again.")
        }
    }

    private var routineInformation: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(routine.name)
                .font(.largeTitle)
                .fontWeight(.bold)

            if !routine.routineDescription.isEmpty {
                Text(routine.routineDescription)
                    .foregroundStyle(.secondary)
            }

            Label(routine.goal, systemImage: "target")
                .foregroundStyle(.blue)

            Label(
                routine.difficulty,
                systemImage: "chart.bar.fill"
            )
            .foregroundStyle(.secondary)

            Label(
                "\(workoutDays) workout days per week",
                systemImage: "calendar"
            )
            .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var activationButton: some View {
        Button {
            activateRoutine()
        } label: {
            Label(
                routine.isActive
                    ? "Active Routine"
                    : "Activate Routine",
                systemImage: routine.isActive
                    ? "checkmark.circle.fill"
                    : "play.circle.fill"
            )
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                routine.isActive ? Color.green : Color.blue
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(routine.isActive)
    }

    private func dayCard(_ day: WorkoutDay) -> some View {
        HStack(spacing: 15) {
            Image(systemName:
                day.isRestDay
                    ? "moon.stars.fill"
                    : day.isCardioDay
                        ? "figure.run"
                        : "dumbbell.fill"
            )
            .font(.title2)
            .foregroundStyle(
                day.isRestDay ? Color.gray : Color.blue
            )
            .frame(width: 45)

            VStack(alignment: .leading, spacing: 6) {
                Text(day.dayName)
                    .font(.headline)

                Text(day.displayName)
                    .foregroundStyle(.secondary)

                Text(
                    day.isRestDay
                        ? "No exercises scheduled"
                        : "\(day.exercises.count) exercises"
                )
                .font(.caption)
                .foregroundStyle(.blue)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func activateRoutine() {
        for savedRoutine in routines {
            savedRoutine.isActive =
                savedRoutine.id == routine.id
        }

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            showError = true
        }
    }
}
