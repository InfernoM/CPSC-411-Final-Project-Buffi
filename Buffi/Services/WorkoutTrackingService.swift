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

        let startOfDay = calendar.startOfDay(
            for: date
        )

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

    static func completeExercise(
        _ scheduledExercise: ScheduledExercise,
        routine: WorkoutRoutine,
        workoutName: String,
        date: Date,
        context: ModelContext
    ) throws {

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

        do {
            try context.save()

        } catch {
            context.rollback()
            throw error
        }
    }

    // Compatibility with the original TodayView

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
