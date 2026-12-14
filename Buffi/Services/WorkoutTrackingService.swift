import Foundation
import SwiftData

@MainActor
struct WorkoutTrackingService {

    static func completedRecords(
        for scheduledExercise: ScheduledExercise,
        on date: Date,
        context: ModelContext
    ) throws -> [CompletedExercise] {

        let calendar = Calendar.current

        let startOfDay = calendar.startOfDay(for: date)

        let endOfDay = calendar.date(
            byAdding: .day,
            value: 1,
            to: startOfDay
        )!

        let scheduledID = scheduledExercise.id

        let descriptor = FetchDescriptor<CompletedExercise>(
            predicate: #Predicate<CompletedExercise> { record in
                record.scheduledExerciseID == scheduledID &&
                record.completedAt >= startOfDay &&
                record.completedAt < endOfDay
            }
        )

        return try context.fetch(descriptor)
    }

    static func completeExercise(
        _ scheduledExercise: ScheduledExercise,
        routine: WorkoutRoutine,
        day: WorkoutDay,
        date: Date,
        context: ModelContext
    ) throws {

        // Only allow completion for today's workout.
        guard Calendar.current.isDateInToday(date) else {
            return
        }

        guard scheduledExercise.exercise != nil else {
            return
        }

        // Prevent duplicate completion records.
        let existingRecords = try completedRecords(
            for: scheduledExercise,
            on: date,
            context: context
        )

        guard existingRecords.isEmpty else {
            return
        }

        // Create a session for this completion.
        let session = WorkoutSession(
            date: date,
            routineName: routine.name,
            workoutName: day.displayName
        )

        context.insert(session)

        // Store a snapshot of the completed exercise.
        let completedExercise = CompletedExercise(
            scheduledExercise: scheduledExercise,
            completedAt: Date()
        )

        context.insert(completedExercise)

        completedExercise.session = session

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    static func undoCompletion(
        _ scheduledExercise: ScheduledExercise,
        date: Date,
        context: ModelContext
    ) throws {

        guard Calendar.current.isDateInToday(date) else {
            return
        }

        let records = try completedRecords(
            for: scheduledExercise,
            on: date,
            context: context
        )

        for record in records {

            if let session = record.session,
               session.completedExercises.count == 1 {

                context.delete(session)

            } else {
                context.delete(record)
            }
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
