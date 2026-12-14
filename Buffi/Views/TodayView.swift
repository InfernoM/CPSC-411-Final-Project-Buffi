import SwiftUI
import SwiftData

struct TodayView: View {

    @Environment(\.modelContext) private var modelContext

    @Binding var selectedTab: Int

    @Query private var routines: [WorkoutRoutine]

    @Query private var completedExercises: [CompletedExercise]

    @State private var selectedDate = Date()
    @State private var showError = false

    // MARK: - Workout Information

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

    private var completedIDs: Set<UUID> {

        let calendar = Calendar.current

        let records = completedExercises.filter {
            calendar.isDate(
                $0.completedAt,
                inSameDayAs: selectedDate
            )
        }

        return Set(
            records.map { $0.scheduledExerciseID }
        )
    }

    private var completedCount: Int {

        guard let day = selectedDay else {
            return 0
        }

        return day.exercises.filter {
            completedIDs.contains($0.id)
        }.count
    }

    private var totalExercises: Int {
        selectedDay?.exercises.count ?? 0
    }

    private var workoutComplete: Bool {
        totalExercises > 0 &&
        completedCount == totalExercises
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

    // MARK: - Main View

    var body: some View {

        List {

            if let routine = activeRoutine {

                routineHeader(routine)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                WeeklyCalendarView(
                    routine: routine,
                    selectedDate: $selectedDate
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

                dateHeader
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                if let day = selectedDay, !day.isRestDay {

                    workoutHeader(day)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                    WorkoutProgressView(
                        completed: completedCount,
                        total: totalExercises
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    ForEach(day.exercises.sorted {
                        $0.order < $1.order
                    }) { scheduled in

                        exerciseListRow(
                            scheduled: scheduled,
                            routine: routine,
                            day: day
                        )
                    }

                    if workoutComplete {

                        workoutCompleteView
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }

                } else {

                    restDayView
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }

            } else {

                noRoutineView
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Buffi")
        .alert(
            "Unable to Update Workout",
            isPresented: $showError
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your workout could not be updated. Please try again.")
        }
    }

    // MARK: - Active Routine Header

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
            .buttonStyle(.plain)
        }
    }

    // MARK: - Date Header

    private var dateHeader: some View {

        HStack {

            Text(
                selectedDate.formatted(
                    .dateTime.weekday(.wide).month(.wide).day()
                )
            )
            .foregroundStyle(.secondary)

            Spacer()

            if isToday {

                Text("Today")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)

            } else {

                Button("Back to Today") {
                    withAnimation {
                        selectedDate = Date()
                    }
                }
                .font(.caption)
                .fontWeight(.semibold)
                .buttonStyle(.plain)
                .foregroundStyle(.blue)
            }
        }
    }

    // MARK: - Workout Header

    private func workoutHeader(
        _ day: WorkoutDay
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(day.displayName)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("\(day.exercises.count) exercises scheduled")
                .foregroundStyle(.secondary)

            if isToday {

                Text("Swipe left on an exercise to mark it as done.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

            } else {

                Text("Workout Preview")
                    .font(.caption)
                    .foregroundStyle(.blue)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Exercise Rows

    private func exerciseListRow(
        scheduled: ScheduledExercise,
        routine: WorkoutRoutine,
        day: WorkoutDay
    ) -> some View {

        let isCompleted = completedIDs.contains(scheduled.id)

        return Group {

            if let exercise = scheduled.exercise {

                NavigationLink {

                    ExerciseDefinitionDetailView(
                        exercise: exercise
                    )

                } label: {

                    DailyExerciseRow(
                        scheduled: scheduled,
                        isCompleted: isCompleted
                    )
                }

            } else {

                DailyExerciseRow(
                    scheduled: scheduled,
                    isCompleted: isCompleted
                )
            }
        }
        .listRowBackground(
            isCompleted
                ? Color.green.opacity(0.20)
                : Color(white: 0.10)
        )
        .listRowSeparator(.hidden)
        .swipeActions(
            edge: .trailing,
            allowsFullSwipe: false
        ) {

            if isToday {

                if isCompleted {

                    Button {

                        undoExercise(scheduled)

                    } label: {

                        Label(
                            "Undo",
                            systemImage: "arrow.uturn.backward"
                        )
                    }
                    .tint(.orange)

                } else if scheduled.exercise != nil {

                    Button {

                        completeExercise(
                            scheduled,
                            routine: routine,
                            day: day
                        )

                    } label: {

                        Label(
                            "Done",
                            systemImage: "checkmark"
                        )
                    }
                    .tint(.green)
                }
            }
        }
        .contextMenu {

            if isToday {

                if isCompleted {

                    Button {

                        undoExercise(scheduled)

                    } label: {

                        Label(
                            "Undo Completion",
                            systemImage: "arrow.uturn.backward"
                        )
                    }

                } else if scheduled.exercise != nil {

                    Button {

                        completeExercise(
                            scheduled,
                            routine: routine,
                            day: day
                        )

                    } label: {

                        Label(
                            "Mark as Done",
                            systemImage: "checkmark.circle"
                        )
                    }
                }
            }
        }
    }

    // MARK: - Workout Complete

    private var workoutCompleteView: some View {

        VStack(spacing: 16) {

            Image(systemName: "trophy.fill")
                .font(.system(size: 50))
                .foregroundStyle(.green)

            Text("Workout Complete!")
                .font(.title2)
                .fontWeight(.bold)

            Text("You've completed all your scheduled exercises.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Text("\(completedCount) exercises completed")
                .font(.headline)
                .foregroundStyle(.green)
        }
        .padding(25)
        .frame(maxWidth: .infinity)
        .background(Color.green.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - No Active Routine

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
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Rest Day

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

    // MARK: - Upcoming Workout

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

    // MARK: - Complete Exercise

    private func completeExercise(
        _ scheduled: ScheduledExercise,
        routine: WorkoutRoutine,
        day: WorkoutDay
    ) {

        do {

            try WorkoutTrackingService.completeExercise(
                scheduled,
                routine: routine,
                day: day,
                date: selectedDate,
                context: modelContext
            )

        } catch {

            showError = true

            print("Completion error: \(error)")
        }
    }

    // MARK: - Undo Exercise

    private func undoExercise(
        _ scheduled: ScheduledExercise
    ) {

        do {

            try WorkoutTrackingService.undoCompletion(
                scheduled,
                date: selectedDate,
                context: modelContext
            )

        } catch {

            showError = true

            print("Undo error: \(error)")
        }
    }
}
