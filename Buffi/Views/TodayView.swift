import SwiftUI
import SwiftData

struct TodayView: View {
    @Binding var selectedTab: Int

    @Query private var routines: [WorkoutRoutine]

    private var activeRoutine: WorkoutRoutine? {
        routines.first { $0.isActive }
    }

    private var today: WorkoutDay? {
        let weekday = Calendar.current.component(
            .weekday,
            from: Date()
        )

        return activeRoutine?.days.first {
            $0.weekday == weekday
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                Text(Date().formatted(
                    .dateTime.weekday(.wide).month(.wide).day()
                ))
                .foregroundStyle(.secondary)

                if activeRoutine == nil {
                    noRoutineView
                } else if let today = today, !today.isRestDay {
                    workoutView(day: today)
                } else {
                    restDayView
                }
            }
            .padding()
        }
        .navigationTitle("Buffi")
        .background(Color.black.ignoresSafeArea())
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
                    .background(.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var restDayView: some View {
        VStack(spacing: 20) {
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue)

            Text("Rest Day!")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Take today to recover and prepare for your next workout.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func workoutView(day: WorkoutDay) -> some View {
        VStack(alignment: .leading, spacing: 16) {

            Text(day.displayName)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("\(day.exercises.count) exercises scheduled")
                .foregroundStyle(.secondary)

            ForEach(day.exercises.sorted {
                $0.order < $1.order
            }) { scheduled in

                HStack {
                    Image(systemName:
                        scheduled.exercise?.isCardio == true
                        ? "figure.run"
                        : "dumbbell.fill"
                    )
                    .foregroundStyle(.blue)
                    .frame(width: 40)

                    VStack(alignment: .leading, spacing: 5) {
                        Text(scheduled.exercise?.name ?? "Unknown Exercise")
                            .font(.headline)

                        if scheduled.exercise?.isCardio == true {
                            Text("\(scheduled.duration) minutes")
                                .foregroundStyle(.secondary)
                        } else {
                            Text("\(scheduled.sets) sets × \(scheduled.reps) reps")
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()
                }
                .padding()
                .background(Color(white: 0.10))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}
