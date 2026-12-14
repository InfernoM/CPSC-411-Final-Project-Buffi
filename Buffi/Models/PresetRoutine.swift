// Defines the templates used to build premade routines

import Foundation

struct PresetExercise {
    let name: String
    var sets: Int = 3
    var reps: Int = 10
    var duration: Int = 0
}

struct PresetDay {
    let weekday: Int
    let name: String
    let exercises: [PresetExercise]
}

struct PresetRoutine: Identifiable {
    let id: String
    let name: String
    let description: String
    let goal: String
    let difficulty: String
    let benefits: String
    let bulkingAdvice: String
    let cuttingAdvice: String
    let icon: String
    let days: [PresetDay]

    // Counts days with scheduled exercises
    var workoutDays: Int {
        days.filter {
            !$0.exercises.isEmpty
        }.count
    }

    // Counts the rest days in the routine
    var restDays: Int {
        7 - workoutDays
    }
}
