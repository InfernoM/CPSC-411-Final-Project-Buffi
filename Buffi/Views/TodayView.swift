import SwiftUI
import SwiftData

struct TodayView: View {

    @Environment(\.modelContext) private var modelContext

    @Binding var selectedTab: Int

    @Query private var routines: [WorkoutRoutine]
    @Query private var completedExercises: [CompletedExercise]
    @Query private var dailyWorkouts: [DailyWorkout]

    @State private var selectedDate = Date()
    @State private var editingWorkout: DailyWorkout?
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

    private var customizedWorkout: DailyWorkout? {

        guard let routine = activeRoutine else {
            return nil
        }

        return dailyWorkouts.first {
            $0.routineID == routine.id &&
            Calendar.current.isDate(
                $0.date,
                inSameDayAs: selectedDate
            )
        }
    }

    private var selectedExercises: [ScheduledExercise] {

        let exercises =
            customizedWorkout?.exercises ??
            selectedDay?.exercises ??
            []

        return exercises.sorted {
            $0.order < $1.order
        }
    }

    private var workoutName: String {

        if selectedExercises.isEmpty {
            return "Rest Day"
        }

        if selectedExercises.allSatisfy({
            $0.exercise?.isCardio == true
        }) {
            return "Cardio Day"
        }

        let name =
            customizedWorkout?.name ??
            selectedDay?.name ??
            ""

        return name.isEmpty || name == "Rest Day"
            || name == "Cardio Day"
            ? "Workout Day"
            : name
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    // MARK: - Completion Tracking

    private var completedIDs: Set<UUID> {

        let records = completedExercises.filter {
            Calendar.current.isDate(
                $0.completedAt,
                inSameDayAs: selectedDate
            )
        }

        return Set(
            records.map { $0.scheduledExerciseID }
        )
    }

    private var completedCount: Int {

        selectedExercises.filter {
            completedIDs.contains($0.trackingID)
        }.count
    }

    private var totalExercises: Int {
        selectedExercises.count
    }

    private var workoutComplete: Bool {

        totalExercises > 0 &&
        completedCount == totalExercises
    }

    // MARK: - Next Workout

    private var nextWorkout:
        (date: Date, name: String, count: Int)? {

        guard let routine = activeRoutine else {
            return nil
        }

        let calendar = Calendar.current

        for offset in 1...14 {

            guard let date = calendar.date(
                byAdding: .day,
                value: offset,
                to: selectedDate
            ) else {
                continue
            }

            // Check for a customized workout first.

            if let custom = dailyWorkouts.first(where: {
                $0.routineID == routine.id &&
                calendar.isDate(
                    $0.date,
                    inSameDayAs: date
                )
            }) {

                if !custom.exercises.isEmpty {

                    return (
                        date,
                        custom.displayName,
                        custom.exercises.count
                    )
                }

                continue
            }

            // Otherwise use the repeating routine.

            let weekday = calendar.component(
                .weekday,
                from: date
            )

            if let day = routine.days.first(where: {
                $0.weekday == weekday &&
                !$0.isRestDay
            }) {

                return (
                    date,
                    day.displayName,
                    day.exercises.count
                )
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

                workoutHeader
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                if customizedWorkout != nil {

                    customizationLabel
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }

                if selectedExercises.isEmpty {

                    restDayView
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                } else {

                    WorkoutProgressView(
                        completed: completedCount,
                        total: totalExercises
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    ForEach(selectedExercises) { scheduled in

                        exerciseListRow(
                            scheduled: scheduled,
                            routine: routine
                        )
                    }

                    if workoutComplete {

                        workoutCompleteView
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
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

        .sheet(item: $editingWorkout) { workout in

            NavigationStack {

                DailyWorkoutEditorView(
                    workout: workout
                )
            }
        }

        .alert(
            "Unable to Update Workout",
            isPresented: $showError
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text("Your workout could not be updated. Please try again.")
        }
    }

    // MARK: - Routine Header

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
                    .dateTime.weekday(.wide)
                        .month(.wide)
                        .day()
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

    private var workoutHeader: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack(alignment: .center) {

                Text(
                    selectedExercises.isEmpty
                        ? "Rest Day!"
                        : workoutName
                )
                .font(.largeTitle)
                .fontWeight(.bold)

                Spacer()

                Button {

                    editWorkout()

                } label: {

                    Label(
                        "Edit Workout",
                        systemImage: "pencil"
                    )
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
                    .padding(10)
                    .background(
                        Color.blue.opacity(0.15)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 10)
                    )
                }
                .buttonStyle(.plain)
            }

            if !selectedExercises.isEmpty {

                Text("\(totalExercises) exercises scheduled")
                    .foregroundStyle(.secondary)

                Text("Swipe left on an exercise to mark it as done.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Customization Label

    private var customizationLabel: some View {

        HStack(spacing: 8) {

            Image(systemName: "calendar.badge.clock")

            Text("Customized for this date only")
                .fontWeight(.medium)

            Spacer()
        }
        .font(.caption)
        .foregroundStyle(.blue)
        .padding(12)
        .background(Color.blue.opacity(0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 10)
        )
    }

    // MARK: - Exercise Rows

    private func exerciseListRow(
        scheduled: ScheduledExercise,
        routine: WorkoutRoutine
    ) -> some View {

        let isCompleted =
            completedIDs.contains(scheduled.trackingID)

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
                        routine: routine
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

        .contextMenu {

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
                        routine: routine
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
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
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
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - Rest Day

    private var restDayView: some View {

        VStack(spacing: 20) {

            VStack(spacing: 16) {

                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                Text("Time to Recover")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("There are no exercises scheduled for this date.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button {

                    editWorkout()

                } label: {

                    Label(
                        "Add a Workout",
                        systemImage: "plus.circle.fill"
                    )
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
                }
                .buttonStyle(.plain)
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
                    name: next.name,
                    count: next.count
                )
            }
        }
    }

    // MARK: - Upcoming Workout

    private func nextWorkoutCard(
        date: Date,
        name: String,
        count: Int
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("Next Workout")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(name)
                .font(.title2)
                .fontWeight(.bold)

            Text(
                date.formatted(
                    .dateTime.weekday(.wide)
                        .month(.wide)
                        .day()
                )
            )
            .foregroundStyle(.blue)

            Text("\(count) exercises scheduled")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Edit Workout

    private func editWorkout() {

        guard let routine = activeRoutine else {
            return
        }

        do {

            let workout = try DailyWorkoutService.createWorkout(
                routine: routine,
                day: selectedDay,
                date: selectedDate,
                context: modelContext
            )

            editingWorkout = workout

        } catch {

            showError = true
            print("Daily workout error: \(error)")
        }
    }

    // MARK: - Complete Exercise

    private func completeExercise(
        _ scheduled: ScheduledExercise,
        routine: WorkoutRoutine
    ) {

        do {

            try WorkoutTrackingService.completeExercise(
                scheduled,
                routine: routine,
                workoutName: workoutName,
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
