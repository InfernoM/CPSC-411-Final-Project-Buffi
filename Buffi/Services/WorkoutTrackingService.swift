// Manages exercise completion and undo for individual dates

import Foundation
import SwiftData

@MainActor
struct WorkoutTrackingService {

    // Finds completion records for an exercise on a specific date
    static func completedRecords(
        for scheduledExercise: ScheduledExercise,
        on date: Date,
        context: ModelContext
    ) throws -> [CompletedExercise] {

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
            return []
        }

        let scheduledID = scheduledExercise.trackingID

        let descriptor = FetchDescriptor<CompletedExercise>(
            predicate: #Predicate<CompletedExercise> { record in
                record.scheduledExerciseID == scheduledID &&
                record.completedAt >= startOfDay &&
                record.completedAt < endOfDay
            }
        )

        return try context.fetch(descriptor)
    }

    // Records an exercise as completed for the selected date
    static func completeExercise(
        _ scheduledExercise: ScheduledExercise,
        routine: WorkoutRoutine,
        workoutName: String,
        date: Date,
        context: ModelContext
    ) throws {

        // Checks that the required values are available before continuing
        guard scheduledExercise.exercise != nil else {
            return
        }

        let existingRecords = try completedRecords(
            for: scheduledExercise,
            on: date,
            context: context
        )

        guard existingRecords.isEmpty else {
            return
        }

        let completionDate =
            Calendar.current.isDateInToday(date)
                ? Date()
                : date

        let session = WorkoutSession(
            date: completionDate,
            routineName: routine.name,
            workoutName: workoutName
        )

        context.insert(session)

        let completedExercise = CompletedExercise(
            scheduledExercise: scheduledExercise,
            completedAt: completionDate
        )

        context.insert(completedExercise)

        completedExercise.session = session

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

    // Compatibility with the original TodayView

    // Records an exercise as completed for the selected date
    static func completeExercise(
        _ scheduledExercise: ScheduledExercise,
        routine: WorkoutRoutine,
        day: WorkoutDay,
        date: Date,
        context: ModelContext
    ) throws {

        try completeExercise(
            scheduledExercise,
            routine: routine,
            workoutName: day.displayName,
            date: date,
            context: context
        )
    }

    // Removes completion records for an exercise on the selected date
    static func undoCompletion(
        _ scheduledExercise: ScheduledExercise,
        date: Date,
        context: ModelContext
    ) throws {

        let records = try completedRecords(
            for: scheduledExercise,
            on: date,
            context: context
        )

        // Processes each item in the collection
        for record in records {

            if let session = record.session,
               session.completedExercises.count == 1 {

                context.delete(session)

            } else {

                context.delete(record)
            }
        }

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
}
