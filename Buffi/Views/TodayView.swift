// Displays and manages the workout for the selected calendar date

import SwiftUI
import SwiftData

struct TodayView: View {

    @Environment(\.modelContext) private var modelContext

    @Binding var selectedTab: Int

    // Retrieves saved records from SwiftData and keeps the view updated
    @Query private var routines: [WorkoutRoutine]
    // Retrieves saved records from SwiftData and keeps the view updated
    @Query private var completedExercises: [CompletedExercise]
    // Retrieves saved records from SwiftData and keeps the view updated
    @Query private var dailyWorkouts: [DailyWorkout]

    @State private var selectedDate = Date()
    @State private var editingWorkout: DailyWorkout?
    @State private var showError = false

    // MARK: - Workout Information

    // Finds the currently active workout routine
    private var activeRoutine: WorkoutRoutine? {
        routines.first { $0.isActive }
    }

    // Finds the repeating workout day for the selected date
    private var selectedDay: WorkoutDay? {

        let weekday = Calendar.current.component(
            .weekday,
            from: selectedDate
        )

        return activeRoutine?.days.first {
            $0.weekday == weekday
        }
    }

    // Finds the customized workout for the selected routine and date
    private var customizedWorkout: DailyWorkout? {

        // Checks that the required values are available before continuing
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

    // Returns the customized exercises or the repeating workout in order
    private var selectedExercises: [ScheduledExercise] {

        let exercises =
            customizedWorkout?.exercises ??
            selectedDay?.exercises ??
            []

        return exercises.sorted {
            $0.order < $1.order
        }
    }

    // Determines the workout title from its exercises and saved name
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

    // Checks whether the selected date is today
    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    // MARK: - Completion Tracking

    // Collects the tracking IDs completed on the selected date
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

    // Counts completed exercises
    private var completedCount: Int {

        selectedExercises.filter {
            completedIDs.contains($0.trackingID)
        }.count
    }

    // Counts exercises scheduled for the selected date
    private var totalExercises: Int {
        selectedExercises.count
    }

    // Checks whether all scheduled exercises have been completed
    private var workoutComplete: Bool {

        totalExercises > 0 &&
        completedCount == totalExercises
    }

    // MARK: - Next Workout

    // Finds the next scheduled workout while respecting daily customizations
    private var nextWorkout:
        (date: Date, name: String, count: Int)? {

        // Checks that the required values are available before continuing
        guard let routine = activeRoutine else {
            return nil
        }

        let calendar = Calendar.current

        // Processes each item in the collection
        for offset in 1...14 {

            // Checks that the required values are available before continuing
            guard let date = calendar.date(
                byAdding: .day,
                value: offset,
                to: selectedDate
            ) else {
                continue
            }

            // Check for a customized workout first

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

            // Otherwise use the repeating routine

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

    // Builds the interface for today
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

        // Presents the associated editing or selection screen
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

    // Displays the active routine or the selected routine details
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

    // Displays the selected date and a way to return to today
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

    // Displays the selected workout title and editing controls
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

    // Indicates that the workout has been customized for this date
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

    // Displays a daily exercise with completion and undo actions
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

        // Adds swipe actions for managing the selected exercise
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

        // Provides additional actions when the row is long pressed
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

    // Displays a message when the workout is complete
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

    // Prompts the user to choose or create a workout routine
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

    // Displays recovery information and the next workout on rest days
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

    // Displays the date and details of the next scheduled workout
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

    // Creates or retrieves the daily workout and opens its editor
    private func editWorkout() {

        // Checks that the required values are available before continuing
        guard let routine = activeRoutine else {
            return
        }

        // Attempts the operation and handles any errors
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

    // Records an exercise as completed for the selected date
    private func completeExercise(
        _ scheduled: ScheduledExercise,
        routine: WorkoutRoutine
    ) {

        // Attempts the operation and handles any errors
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

    // Calls the tracking service to undo a completed exercise
    private func undoExercise(
        _ scheduled: ScheduledExercise
    ) {

        // Attempts the operation and handles any errors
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
