import SwiftUI
import SwiftData

struct TodayView: View {
    @Binding var selectedTab: Int

    @Query private var routines: [WorkoutRoutine]

    @State private var selectedDate = Date()

    private var activeRoutine: WorkoutRoutine? {
        routines.first { $0.isActive }
    }

    private var selectedDay: WorkoutDay? {
        let weekday = Calendar.current.component(
            .weekday,
            from: selectedDate
        )

        return activeRoutine?.days.first {
            $0.weekday == weekday
        }
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    private var nextWorkout: (date: Date, day: WorkoutDay)? {
        guard let routine = activeRoutine else {
            return nil
        }

        let calendar = Calendar.current

        for offset in 1...7 {
            guard let date = calendar.date(
                byAdding: .day,
                value: offset,
                to: selectedDate
            ) else {
                continue
            }

            let weekday = calendar.component(
                .weekday,
                from: date
            )

            if let day = routine.days.first(where: {
                $0.weekday == weekday && !$0.isRestDay
            }) {
                return (date, day)
            }
        }

        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let routine = activeRoutine {
                    routineHeader(routine)

                    WeeklyCalendarView(
                        routine: routine,
                        selectedDate: $selectedDate
                    )

                    dateHeader

                    if let day = selectedDay, !day.isRestDay {
                        workoutView(day: day)
                    } else {
                        restDayView
                    }

                } else {
                    noRoutineView
                }
            }
            .padding()
        }
        .navigationTitle("Buffi")
        .background(Color.black.ignoresSafeArea())
    }

    private func routineHeader(
        _ routine: WorkoutRoutine
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Active Routine")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(routine.name)
                    .font(.title3)
                    .fontWeight(.semibold)
            }

            Spacer()

            Button {
                selectedTab = 1
            } label: {
                Image(systemName: "calendar")
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .padding(12)
                    .background(Color(white: 0.10))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
            }
        }
    }

    private var dateHeader: some View {
        HStack {
            Text(
                selectedDate.formatted(
                    .dateTime.weekday(.wide).month(.wide).day()
                )
            )
            .foregroundStyle(.secondary)

            Spacer()

            if !isToday {
                Button("Back to Today") {
                    withAnimation {
                        selectedDate = Date()
                    }
                }
                .font(.caption)
                .fontWeight(.semibold)
            } else {
                Text("Today")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
            }
        }
    }

    private var noRoutineView: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 55))
                .foregroundStyle(.blue)

            Text("No Active Routine")
                .font(.title2)
                .fontWeight(.bold)

            Text("Choose a workout routine or create your own to get started.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                selectedTab = 1
            } label: {
                Text("Choose Workout Routine")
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
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var restDayView: some View {
        VStack(spacing: 20) {
            VStack(spacing: 16) {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                Text("Rest Day!")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Take time to recover and prepare for your next workout.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(30)
            .frame(maxWidth: .infinity)
            .background(Color(white: 0.10))
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )

            if let next = nextWorkout {
                nextWorkoutCard(
                    date: next.date,
                    day: next.day
                )
            }
        }
    }

    private func nextWorkoutCard(
        date: Date,
        day: WorkoutDay
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Next Workout")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(day.displayName)
                .font(.title2)
                .fontWeight(.bold)

            Text(
                date.formatted(
                    .dateTime.weekday(.wide).month(.wide).day()
                )
            )
            .foregroundStyle(.blue)

            Text("\(day.exercises.count) exercises scheduled")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func workoutView(
        day: WorkoutDay
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(day.displayName)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("\(day.exercises.count) exercises scheduled")
                .foregroundStyle(.secondary)

            ForEach(day.exercises.sorted {
                $0.order < $1.order
            }) { scheduled in

                if let exercise = scheduled.exercise {
                    NavigationLink {
                        ExerciseDefinitionDetailView(
                            exercise: exercise
                        )
                    } label: {
                        exerciseRow(scheduled)
                    }
                    .buttonStyle(.plain)
                } else {
                    exerciseRow(scheduled)
                }
            }
        }
    }

    private func exerciseRow(
        _ scheduled: ScheduledExercise
    ) -> some View {
        HStack(spacing: 15) {
            Image(systemName:
                scheduled.exercise?.isCardio == true
                    ? "figure.run"
                    : "dumbbell.fill"
            )
            .font(.title2)
            .foregroundStyle(
                scheduled.exercise?.isCardio == true
                    ? Color.orange
                    : Color.blue
            )
            .frame(width: 40)

            VStack(alignment: .leading, spacing: 6) {
                Text(
                    scheduled.exercise?.name
                        ?? "Unknown Exercise"
                )
                .font(.headline)

                if scheduled.exercise?.isCardio == true {
                    Text("\(scheduled.duration) minutes")
                        .foregroundStyle(.secondary)
                } else {
                    Text(
                        "\(scheduled.sets) sets × \(scheduled.reps) reps"
                    )
                    .foregroundStyle(.secondary)

                    if scheduled.weight > 0 {
                        Text(
                            "\(scheduled.weight, specifier: "%.1f") lbs"
                        )
                        .font(.caption)
                        .foregroundStyle(.blue)
                    }
                }

                if !scheduled.notes.isEmpty {
                    Text(scheduled.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
