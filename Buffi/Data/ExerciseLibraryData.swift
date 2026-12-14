// Defines and initializes the built-in exercise library

import Foundation
import SwiftData

struct ExerciseLibraryData {

    @MainActor
    // Adds missing built-in exercises to the database without duplicating names
    static func seedExercises(context: ModelContext) throws {
        let descriptor = FetchDescriptor<ExerciseDefinition>()
        let existingExercises = try context.fetch(descriptor)

        var existingNames = Set(
            existingExercises.map { $0.name.lowercased() }
        )

        let exercises = makeExercises()

        // Processes each item in the collection
        for exercise in exercises {
            let name = exercise.name.lowercased()

            if !existingNames.contains(name) {
                context.insert(exercise)
                existingNames.insert(name)
            }
        }

        // Persists the changes to the database
        try context.save()
    }

    // Creates the built-in strength and cardio exercise definitions
    private static func makeExercises() -> [ExerciseDefinition] {
        [
            // Defines the built-in chest exercises
            // MARK: - Chest

            ExerciseDefinition(
                name: "Barbell Bench Press",
                primaryMuscles: ["Chest"],
                secondaryMuscles: ["Triceps", "Shoulders"],
                equipment: "Barbell, Bench",
                instructions: "Lie on a flat bench. Lower the bar toward your chest, then press it upward.",
                imageName: "barbell_bench_press"
            ),

            ExerciseDefinition(
                name: "Incline Dumbbell Press",
                primaryMuscles: ["Chest"],
                secondaryMuscles: ["Shoulders", "Triceps"],
                equipment: "Dumbbells, Incline Bench",
                instructions: "Lie on an incline bench and press the dumbbells upward with controlled movement.",
                imageName: "incline_dumbbell_press"
            ),

            ExerciseDefinition(
                name: "Dumbbell Bench Press",
                primaryMuscles: ["Chest"],
                secondaryMuscles: ["Triceps", "Shoulders"],
                equipment: "Dumbbells, Bench",
                instructions: "Lie on a flat bench and press the dumbbells upward before slowly lowering them.",
                imageName: "dumbbell_bench_press"
            ),

            ExerciseDefinition(
                name: "Cable Fly",
                primaryMuscles: ["Chest"],
                secondaryMuscles: ["Shoulders"],
                equipment: "Cable Machine",
                instructions: "Bring the cable handles together in front of your chest while maintaining a slight bend in your elbows.",
                imageName: "cable_fly"
            ),

            ExerciseDefinition(
                name: "Push-Up",
                primaryMuscles: ["Chest"],
                secondaryMuscles: ["Triceps", "Shoulders", "Abs"],
                equipment: "Bodyweight",
                instructions: "Maintain a straight body position, lower your chest toward the floor, and push back up.",
                imageName: "push_up"
            ),

            // Defines the built-in back exercises
            // MARK: - Back

            ExerciseDefinition(
                name: "Lat Pulldown",
                primaryMuscles: ["Back"],
                secondaryMuscles: ["Biceps", "Forearms"],
                equipment: "Cable Machine",
                instructions: "Pull the bar toward your upper chest while keeping your torso stable.",
                imageName: "lat_pulldown"
            ),

            ExerciseDefinition(
                name: "Pull-Up",
                primaryMuscles: ["Back"],
                secondaryMuscles: ["Biceps", "Forearms"],
                equipment: "Pull-Up Bar",
                instructions: "Pull your body upward until your chin reaches the bar, then lower yourself with control.",
                imageName: "pull_up"
            ),

            ExerciseDefinition(
                name: "Barbell Row",
                primaryMuscles: ["Back"],
                secondaryMuscles: ["Biceps", "Forearms"],
                equipment: "Barbell",
                instructions: "Hinge forward at the hips and pull the bar toward your torso while maintaining a neutral spine.",
                imageName: "barbell_row"
            ),

            ExerciseDefinition(
                name: "Seated Cable Row",
                primaryMuscles: ["Back"],
                secondaryMuscles: ["Biceps", "Forearms"],
                equipment: "Cable Machine",
                instructions: "Sit upright and pull the handle toward your torso while squeezing your shoulder blades.",
                imageName: "seated_cable_row"
            ),

            ExerciseDefinition(
                name: "Single-Arm Dumbbell Row",
                primaryMuscles: ["Back"],
                secondaryMuscles: ["Biceps", "Forearms"],
                equipment: "Dumbbell, Bench",
                instructions: "Support yourself on a bench and pull the dumbbell toward your hip.",
                imageName: "dumbbell_row"
            ),

            // Defines the built-in shoulders exercises
            // MARK: - Shoulders

            ExerciseDefinition(
                name: "Dumbbell Shoulder Press",
                primaryMuscles: ["Shoulders"],
                secondaryMuscles: ["Triceps"],
                equipment: "Dumbbells",
                instructions: "Press the dumbbells overhead from shoulder height and lower them slowly.",
                imageName: "shoulder_press"
            ),

            ExerciseDefinition(
                name: "Barbell Overhead Press",
                primaryMuscles: ["Shoulders"],
                secondaryMuscles: ["Triceps", "Abs"],
                equipment: "Barbell",
                instructions: "Brace your core and press the barbell overhead without excessively arching your back.",
                imageName: "overhead_press"
            ),

            ExerciseDefinition(
                name: "Dumbbell Lateral Raise",
                primaryMuscles: ["Shoulders"],
                equipment: "Dumbbells",
                instructions: "Raise the dumbbells outward to approximately shoulder height and lower them with control.",
                imageName: "lateral_raise"
            ),

            ExerciseDefinition(
                name: "Reverse Fly",
                primaryMuscles: ["Shoulders"],
                secondaryMuscles: ["Back"],
                equipment: "Dumbbells",
                instructions: "Hinge forward and raise your arms outward while keeping a slight bend in your elbows.",
                imageName: "reverse_fly"
            ),

            ExerciseDefinition(
                name: "Face Pull",
                primaryMuscles: ["Shoulders"],
                secondaryMuscles: ["Back"],
                equipment: "Cable Machine",
                instructions: "Pull the rope toward your face while keeping your elbows raised.",
                imageName: "face_pull"
            ),

            // Defines the built-in biceps exercises
            // MARK: - Biceps

            ExerciseDefinition(
                name: "Dumbbell Bicep Curl",
                primaryMuscles: ["Biceps"],
                secondaryMuscles: ["Forearms"],
                equipment: "Dumbbells",
                instructions: "Curl the dumbbells upward while keeping your elbows close to your sides.",
                imageName: "bicep_curl"
            ),

            ExerciseDefinition(
                name: "Hammer Curl",
                primaryMuscles: ["Biceps", "Forearms"],
                equipment: "Dumbbells",
                instructions: "Hold the dumbbells with your palms facing inward and curl them toward your shoulders.",
                imageName: "hammer_curl"
            ),

            ExerciseDefinition(
                name: "Preacher Curl",
                primaryMuscles: ["Biceps"],
                secondaryMuscles: ["Forearms"],
                equipment: "Preacher Bench, EZ Bar",
                instructions: "Rest your upper arms on the preacher bench and curl the weight upward.",
                imageName: "preacher_curl"
            ),

            ExerciseDefinition(
                name: "Cable Bicep Curl",
                primaryMuscles: ["Biceps"],
                secondaryMuscles: ["Forearms"],
                equipment: "Cable Machine",
                instructions: "Curl the cable attachment upward while keeping your upper arms stationary.",
                imageName: "cable_bicep_curl"
            ),

            // Defines the built-in triceps exercises
            // MARK: - Triceps

            ExerciseDefinition(
                name: "Tricep Pushdown",
                primaryMuscles: ["Triceps"],
                equipment: "Cable Machine",
                instructions: "Push the cable attachment downward by extending your elbows.",
                imageName: "tricep_pushdown"
            ),

            ExerciseDefinition(
                name: "Overhead Tricep Extension",
                primaryMuscles: ["Triceps"],
                equipment: "Dumbbell",
                instructions: "Hold the dumbbell overhead, bend your elbows to lower it behind your head, and extend your arms.",
                imageName: "tricep_extension"
            ),

            ExerciseDefinition(
                name: "Skull Crusher",
                primaryMuscles: ["Triceps"],
                equipment: "EZ Bar, Bench",
                instructions: "Lie on a bench and bend your elbows to lower the weight toward your head before extending your arms.",
                imageName: "skull_crusher"
            ),

            ExerciseDefinition(
                name: "Tricep Dip",
                primaryMuscles: ["Triceps"],
                secondaryMuscles: ["Chest", "Shoulders"],
                equipment: "Dip Bars",
                instructions: "Lower your body by bending your elbows, then press yourself back up.",
                imageName: "tricep_dip"
            ),

            // Defines the built-in forearms exercises
            // MARK: - Forearms

            ExerciseDefinition(
                name: "Wrist Curl",
                primaryMuscles: ["Forearms"],
                equipment: "Dumbbells",
                instructions: "Support your forearms and curl the weights upward using your wrists.",
                imageName: "wrist_curl"
            ),

            ExerciseDefinition(
                name: "Reverse Wrist Curl",
                primaryMuscles: ["Forearms"],
                equipment: "Dumbbells",
                instructions: "Support your forearms with your palms facing downward and extend your wrists upward.",
                imageName: "reverse_wrist_curl"
            ),

            // Defines the built-in quadriceps exercises
            // MARK: - Quadriceps

            ExerciseDefinition(
                name: "Barbell Squat",
                primaryMuscles: ["Quadriceps", "Glutes"],
                secondaryMuscles: ["Hamstrings", "Abs"],
                equipment: "Barbell, Squat Rack",
                instructions: "Bend your knees and hips to lower into a squat, then stand back up with control.",
                imageName: "barbell_squat"
            ),

            ExerciseDefinition(
                name: "Leg Press",
                primaryMuscles: ["Quadriceps", "Glutes"],
                secondaryMuscles: ["Hamstrings"],
                equipment: "Leg Press Machine",
                instructions: "Lower the platform by bending your knees, then press it away without locking your knees forcefully.",
                imageName: "leg_press"
            ),

            ExerciseDefinition(
                name: "Leg Extension",
                primaryMuscles: ["Quadriceps"],
                equipment: "Leg Extension Machine",
                instructions: "Extend your knees to raise the padded lever, then lower it slowly.",
                imageName: "leg_extension"
            ),

            ExerciseDefinition(
                name: "Bulgarian Split Squat",
                primaryMuscles: ["Quadriceps", "Glutes"],
                secondaryMuscles: ["Hamstrings"],
                equipment: "Dumbbells, Bench",
                instructions: "Place one foot behind you on a bench and lower your body by bending your front knee.",
                imageName: "bulgarian_split_squat"
            ),

            // Defines the built-in hamstrings exercises
            // MARK: - Hamstrings

            ExerciseDefinition(
                name: "Romanian Deadlift",
                primaryMuscles: ["Hamstrings", "Glutes"],
                secondaryMuscles: ["Back", "Forearms"],
                equipment: "Barbell",
                instructions: "Hinge at your hips with slightly bent knees, lower the bar while keeping it close to your legs, and return upright.",
                imageName: "romanian_deadlift"
            ),

            ExerciseDefinition(
                name: "Seated Leg Curl",
                primaryMuscles: ["Hamstrings"],
                equipment: "Leg Curl Machine",
                instructions: "Bend your knees against the machine resistance and return slowly.",
                imageName: "seated_leg_curl"
            ),

            ExerciseDefinition(
                name: "Lying Leg Curl",
                primaryMuscles: ["Hamstrings"],
                equipment: "Leg Curl Machine",
                instructions: "Lie face down and curl your heels toward your glutes.",
                imageName: "lying_leg_curl"
            ),

            // Defines the built-in glutes exercises
            // MARK: - Glutes

            ExerciseDefinition(
                name: "Barbell Hip Thrust",
                primaryMuscles: ["Glutes"],
                secondaryMuscles: ["Hamstrings"],
                equipment: "Barbell, Bench",
                instructions: "Rest your upper back against a bench and drive your hips upward.",
                imageName: "hip_thrust"
            ),

            ExerciseDefinition(
                name: "Glute Bridge",
                primaryMuscles: ["Glutes"],
                secondaryMuscles: ["Hamstrings", "Abs"],
                equipment: "Bodyweight",
                instructions: "Lie on your back with bent knees and raise your hips off the floor.",
                imageName: "glute_bridge"
            ),

            ExerciseDefinition(
                name: "Walking Lunge",
                primaryMuscles: ["Glutes", "Quadriceps"],
                secondaryMuscles: ["Hamstrings"],
                equipment: "Dumbbells",
                instructions: "Step forward, lower into a lunge, and alternate legs as you move forward.",
                imageName: "walking_lunge"
            ),

            // Defines the built-in calves exercises
            // MARK: - Calves

            ExerciseDefinition(
                name: "Standing Calf Raise",
                primaryMuscles: ["Calves"],
                equipment: "Calf Raise Machine",
                instructions: "Raise your heels as high as comfortably possible and lower them slowly.",
                imageName: "standing_calf_raise"
            ),

            ExerciseDefinition(
                name: "Seated Calf Raise",
                primaryMuscles: ["Calves"],
                equipment: "Calf Raise Machine",
                instructions: "While seated, raise your heels against the resistance and lower them with control.",
                imageName: "seated_calf_raise"
            ),

            // Defines the built-in abs exercises
            // MARK: - Abs

            ExerciseDefinition(
                name: "Crunch",
                primaryMuscles: ["Abs"],
                equipment: "Bodyweight",
                instructions: "Lie on your back and curl your shoulders toward your knees without pulling on your neck.",
                imageName: "crunch"
            ),

            ExerciseDefinition(
                name: "Hanging Leg Raise",
                primaryMuscles: ["Abs"],
                secondaryMuscles: ["Forearms"],
                equipment: "Pull-Up Bar",
                instructions: "Hang from a bar and raise your legs using controlled movement.",
                imageName: "hanging_leg_raise"
            ),

            ExerciseDefinition(
                name: "Cable Crunch",
                primaryMuscles: ["Abs"],
                equipment: "Cable Machine",
                instructions: "Kneel beneath the cable and curl your torso downward using your abdominal muscles.",
                imageName: "cable_crunch"
            ),

            // Defines the built-in cardio exercises
            // MARK: - Cardio

            ExerciseDefinition(
                name: "Treadmill",
                equipment: "Treadmill",
                category: "Cardio",
                instructions: "Walk or run at a comfortable speed and adjust the incline as needed.",
                imageName: "treadmill"
            ),

            ExerciseDefinition(
                name: "Stationary Bike",
                equipment: "Stationary Bike",
                category: "Cardio",
                instructions: "Pedal at a sustainable pace and adjust the resistance to your desired intensity.",
                imageName: "stationary_bike"
            ),

            ExerciseDefinition(
                name: "Stair Climber",
                equipment: "Stair Climber",
                category: "Cardio",
                instructions: "Maintain an upright posture while climbing at a comfortable pace.",
                imageName: "stair_climber"
            ),

            ExerciseDefinition(
                name: "Elliptical",
                equipment: "Elliptical Machine",
                category: "Cardio",
                instructions: "Move continuously using the pedals and handles at a sustainable intensity.",
                imageName: "elliptical"
            ),

            ExerciseDefinition(
                name: "Jump Rope",
                equipment: "Jump Rope",
                category: "Cardio",
                instructions: "Jump over the rope using small, controlled jumps and maintain a steady rhythm.",
                imageName: "jump_rope"
            )
        ]
    }
}
