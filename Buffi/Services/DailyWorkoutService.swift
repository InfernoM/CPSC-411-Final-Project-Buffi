import Foundation
import SwiftData

@MainActor
struct DailyWorkoutService {

    // MARK: - Find Customized Workout

    static func findWorkout(
        routine: WorkoutRoutine,
        date: Date,
        context: ModelContext
    ) throws -> DailyWorkout? {

        let calendar = Calendar.current

        let startOfDay = calendar.startOfDay(
            for: date
        )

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

        for original in originalExercises {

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

        do {
            try context.save()
            return dailyWorkout

        } catch {
            context.rollback()
            throw error
        }
    }

    // MARK: - Reset Customized Workout

    static func resetWorkout(
        _ workout: DailyWorkout,
        context: ModelContext
    ) throws {

        modelContextDelete(
            workout,
            context: context
        )

        do {
            try context.save()

        } catch {
            context.rollback()
            throw error
        }
    }

    private static func modelContextDelete(
        _ workout: DailyWorkout,
        context: ModelContext
    ) {
        context.delete(workout)
    }
}
