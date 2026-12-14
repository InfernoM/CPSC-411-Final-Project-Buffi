import Foundation
import SwiftData

enum PresetRoutineError: LocalizedError {
    case exerciseNotFound(String)

    var errorDescription: String? {
        switch self {
        case .exerciseNotFound(let name):
            return "The exercise \(name) could not be found in the exercise library."
        }
    }
}

@MainActor
struct PresetRoutineService {

    static func saveRoutine(
        preset: PresetRoutine,
        activate: Bool,
        context: ModelContext
    ) throws -> WorkoutRoutine {

        let exercises = try context.fetch(
            FetchDescriptor<ExerciseDefinition>()
        )

        let existingRoutines = try context.fetch(
            FetchDescriptor<WorkoutRoutine>()
        )

        // Verify that all required exercises exist.

        for presetDay in preset.days {
            for presetExercise in presetDay.exercises {

                guard exercises.contains(where: {
                    $0.name == presetExercise.name
                }) else {
                    throw PresetRoutineError.exerciseNotFound(
                        presetExercise.name
                    )
                }
            }
        }

        // Deactivate other routines if necessary.

        if activate {
            for routine in existingRoutines {
                routine.isActive = false
            }
        }

        // Create the workout routine.

        let routine = WorkoutRoutine(
            name: preset.name,
            routineDescription: preset.description,
            goal: preset.goal,
            difficulty: preset.difficulty,
            isPreset: true,
            isActive: activate
        )

        context.insert(routine)

        // Create the workout days.

        for presetDay in preset.days {

            let day = WorkoutDay(
                weekday: presetDay.weekday,
                name: presetDay.name
            )

            context.insert(day)

            day.routine = routine

            // Add exercises to each workout day.

            for (index, presetExercise) in
                presetDay.exercises.enumerated() {

                guard let exercise = exercises.first(where: {
                    $0.name == presetExercise.name
                }) else {
                    context.rollback()

                    throw PresetRoutineError.exerciseNotFound(
                        presetExercise.name
                    )
                }

                let scheduled = ScheduledExercise(
                    exercise: exercise,
                    sets: exercise.isCardio
                        ? 0
                        : presetExercise.sets,
                    reps: exercise.isCardio
                        ? 0
                        : presetExercise.reps,
                    weight: 0,
                    duration: exercise.isCardio
                        ? presetExercise.duration
                        : 0,
                    order: index
                )

                context.insert(scheduled)

                scheduled.workoutDay = day
            }
        }

        do {
            try context.save()
            return routine
        } catch {
            context.rollback()
            throw error
        }
    }
}
