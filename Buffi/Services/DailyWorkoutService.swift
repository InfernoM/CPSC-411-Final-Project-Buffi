// Manages date-specific workout copies and resets

import Foundation
import SwiftData

@MainActor
struct DailyWorkoutService {

    // MARK: - Find Customized Workout

    // Looks up a customized workout for a routine and date
    static func findWorkout(
        routine: WorkoutRoutine,
        date: Date,
        context: ModelContext
    ) throws -> DailyWorkout? {

        let calendar = Calendar.current

        let startOfDay = calendar.startOfDay(
            for: date
        )

        // Checks that the required values are available before continuing
        guard let endOfDay = calendar.date(
            byAdding: .day,
            value: 1,
            to: startOfDay
        ) else {
            return nil
        }

        let routineID = routine.id

        let descriptor = FetchDescriptor<DailyWorkout>(
            predicate: #Predicate<DailyWorkout> { workout in
                workout.routineID == routineID &&
                workout.date >= startOfDay &&
                workout.date < endOfDay
            }
        )

        return try context.fetch(descriptor).first
    }

    // MARK: - Create Customized Workout

    // Creates a date-specific copy of the repeating workout if needed
    static func createWorkout(
        routine: WorkoutRoutine,
        day: WorkoutDay?,
        date: Date,
        context: ModelContext
    ) throws -> DailyWorkout {

        if let existingWorkout = try findWorkout(
            routine: routine,
            date: date,
            context: context
        ) {
            return existingWorkout
        }

        let dailyWorkout = DailyWorkout(
            date: date,
            routineID: routine.id,
            name: day?.name ?? ""
        )

        context.insert(dailyWorkout)

        let originalExercises =
            day?.exercises.sorted {
                $0.order < $1.order
            } ?? []

        // Processes each item in the collection
        for original in originalExercises {

            // Checks that the required values are available before continuing
            guard let exercise = original.exercise else {
                continue
            }

            let copy = ScheduledExercise(
                exercise: exercise,
                sets: original.sets,
                reps: original.reps,
                weight: original.weight,
                duration: original.duration,
                notes: original.notes,
                order: original.order,
                originalScheduledExerciseID:
                    original.trackingID
            )

            context.insert(copy)

            copy.dailyWorkout = dailyWorkout
        }

        // Attempts the operation and handles any errors
        do {
            // Persists the changes to the database
            try context.save()
            return dailyWorkout

        } catch {
            // Reverts unsaved changes after an error
            context.rollback()
            throw error
        }
    }

    // MARK: - Reset Customized Workout

    // Removes the daily customization to restore the repeating routine
    static func resetWorkout(
        _ workout: DailyWorkout,
        context: ModelContext
    ) throws {

        modelContextDelete(
            workout,
            context: context
        )

        // Attempts the operation and handles any errors
        do {
            // Persists the changes to the database
            try context.save()

        } catch {
            // Reverts unsaved changes after an error
            context.rollback()
            throw error
        }
    }

    // Removes the customized workout from the model context
    private static func modelContextDelete(
        _ workout: DailyWorkout,
        context: ModelContext
    ) {
        context.delete(workout)
    }
}
