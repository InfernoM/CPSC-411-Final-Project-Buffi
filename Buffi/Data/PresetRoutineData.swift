// Defines the built-in weekly workout plans

import Foundation

struct PresetRoutineData {

    // Collects all available premade workout templates
    static let allRoutines: [PresetRoutine] = [
        pushPullLegs,
        upperLower,
        fullBody,
        broSplit
    ]

    // MARK: - Push Pull Legs

    // Defines the exercises for push days
    private static let pushExercises: [PresetExercise] = [
        PresetExercise(
            name: "Barbell Bench Press",
            sets: 3,
            reps: 8
        ),
        PresetExercise(
            name: "Incline Dumbbell Press",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Dumbbell Shoulder Press",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Dumbbell Lateral Raise",
            sets: 3,
            reps: 12
        ),
        PresetExercise(
            name: "Tricep Pushdown",
            sets: 3,
            reps: 12
        )
    ]

    // Defines the exercises for pull days
    private static let pullExercises: [PresetExercise] = [
        PresetExercise(
            name: "Lat Pulldown",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Seated Cable Row",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Face Pull",
            sets: 3,
            reps: 12
        ),
        PresetExercise(
            name: "Dumbbell Bicep Curl",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Hammer Curl",
            sets: 3,
            reps: 12
        )
    ]

    // Defines the exercises for leg days
    private static let legExercises: [PresetExercise] = [
        PresetExercise(
            name: "Barbell Squat",
            sets: 3,
            reps: 8
        ),
        PresetExercise(
            name: "Romanian Deadlift",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Leg Press",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Seated Leg Curl",
            sets: 3,
            reps: 12
        ),
        PresetExercise(
            name: "Standing Calf Raise",
            sets: 3,
            reps: 15
        ),
        PresetExercise(
            name: "Cable Crunch",
            sets: 3,
            reps: 12
        )
    ]

    // Defines the six-day push pull legs routine
    static let pushPullLegs = PresetRoutine(
        id: "ppl",
        name: "Push Pull Legs",
        description: "A six-day routine that separates workouts into pushing, pulling, and lower-body movements.",
        goal: "Muscle Growth",
        difficulty: "Intermediate",
        benefits: "Trains major muscle groups twice per week and distributes exercises across focused workout days.",
        bulkingAdvice: "Supports muscle growth when combined with adequate protein, recovery, and an appropriate calorie surplus.",
        cuttingAdvice: "Can help maintain muscle during a calorie deficit. Reduce training volume if recovery becomes difficult.",
        icon: "dumbbell.fill",
        days: [
            PresetDay(
                weekday: 2,
                name: "Push Day",
                exercises: pushExercises
            ),
            PresetDay(
                weekday: 3,
                name: "Pull Day",
                exercises: pullExercises
            ),
            PresetDay(
                weekday: 4,
                name: "Leg Day",
                exercises: legExercises
            ),
            PresetDay(
                weekday: 5,
                name: "Push Day",
                exercises: pushExercises
            ),
            PresetDay(
                weekday: 6,
                name: "Pull Day",
                exercises: pullExercises
            ),
            PresetDay(
                weekday: 7,
                name: "Leg Day",
                exercises: legExercises
            ),
            PresetDay(
                weekday: 1,
                name: "Rest Day",
                exercises: []
            )
        ]
    )

    // MARK: - Upper Lower

    // Defines the exercises for upper body days
    private static let upperExercises: [PresetExercise] = [
        PresetExercise(
            name: "Barbell Bench Press",
            sets: 3,
            reps: 8
        ),
        PresetExercise(
            name: "Lat Pulldown",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Seated Cable Row",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Dumbbell Shoulder Press",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Dumbbell Bicep Curl",
            sets: 2,
            reps: 12
        ),
        PresetExercise(
            name: "Tricep Pushdown",
            sets: 2,
            reps: 12
        )
    ]

    // Defines the exercises for lower body days
    private static let lowerExercises: [PresetExercise] = [
        PresetExercise(
            name: "Barbell Squat",
            sets: 3,
            reps: 8
        ),
        PresetExercise(
            name: "Romanian Deadlift",
            sets: 3,
            reps: 10
        ),
        PresetExercise(
            name: "Leg Extension",
            sets: 3,
            reps: 12
        ),
        PresetExercise(
            name: "Seated Leg Curl",
            sets: 3,
            reps: 12
        ),
        PresetExercise(
            name: "Standing Calf Raise",
            sets: 3,
            reps: 15
        ),
        PresetExercise(
            name: "Crunch",
            sets: 3,
            reps: 15
        )
    ]

    // Defines the four-day upper and lower body routine
    static let upperLower = PresetRoutine(
        id: "upper_lower",
        name: "Upper / Lower",
        description: "A four-day routine that alternates between upper-body and lower-body training.",
        goal: "Muscle Growth",
        difficulty: "Intermediate",
        benefits: "Provides a balance between training frequency, strength development, and recovery.",
        bulkingAdvice: "Allows consistent resistance training with three weekly rest days.",
        cuttingAdvice: "Provides additional recovery days while maintaining regular resistance training.",
        icon: "square.split.2x1",
        days: [
            PresetDay(
                weekday: 2,
                name: "Upper Body",
                exercises: upperExercises
            ),
            PresetDay(
                weekday: 3,
                name: "Lower Body",
                exercises: lowerExercises
            ),
            PresetDay(
                weekday: 4,
                name: "Rest Day",
                exercises: []
            ),
            PresetDay(
                weekday: 5,
                name: "Upper Body",
                exercises: upperExercises
            ),
            PresetDay(
                weekday: 6,
                name: "Lower Body",
                exercises: lowerExercises
            ),
            PresetDay(
                weekday: 7,
                name: "Rest Day",
                exercises: []
            ),
            PresetDay(
                weekday: 1,
                name: "Rest Day",
                exercises: []
            )
        ]
    )

    // MARK: - Full Body

    // Defines the exercises for full body days
    private static let fullBodyExercises: [PresetExercise] = [
        PresetExercise(
            name: "Leg Press",
            sets: 2,
            reps: 10
        ),
        PresetExercise(
            name: "Dumbbell Bench Press",
            sets: 2,
            reps: 10
        ),
        PresetExercise(
            name: "Lat Pulldown",
            sets: 2,
            reps: 10
        ),
        PresetExercise(
            name: "Dumbbell Shoulder Press",
            sets: 2,
            reps: 10
        ),
        PresetExercise(
            name: "Seated Leg Curl",
            sets: 2,
            reps: 12
        ),
        PresetExercise(
            name: "Crunch",
            sets: 2,
            reps: 15
        )
    ]

    // Defines the three-day full body routine
    static let fullBody = PresetRoutine(
        id: "full_body",
        name: "Full Body",
        description: "A three-day routine that trains the upper and lower body during each workout.",
        goal: "General Fitness",
        difficulty: "Beginner",
        benefits: "A manageable schedule that provides frequent practice and plenty of recovery time.",
        bulkingAdvice: "A starting point for beginners looking to build muscle and strength.",
        cuttingAdvice: "Maintains regular resistance training while leaving time for optional cardio and recovery.",
        icon: "figure.strengthtraining.traditional",
        days: [
            PresetDay(
                weekday: 2,
                name: "Full Body",
                exercises: fullBodyExercises
            ),
            PresetDay(
                weekday: 3,
                name: "Rest Day",
                exercises: []
            ),
            PresetDay(
                weekday: 4,
                name: "Full Body",
                exercises: fullBodyExercises
            ),
            PresetDay(
                weekday: 5,
                name: "Rest Day",
                exercises: []
            ),
            PresetDay(
                weekday: 6,
                name: "Full Body",
                exercises: fullBodyExercises
            ),
            PresetDay(
                weekday: 7,
                name: "Rest Day",
                exercises: []
            ),
            PresetDay(
                weekday: 1,
                name: "Rest Day",
                exercises: []
            )
        ]
    )

    // MARK: - Bro Split

    // Defines the five-day muscle group split
    static let broSplit = PresetRoutine(
        id: "bro_split",
        name: "Bro Split",
        description: "A five-day routine that focuses on a different major muscle group each day.",
        goal: "Muscle Growth",
        difficulty: "Intermediate",
        benefits: "Allows focused training sessions for individual muscle groups. Most groups receive direct training once per week.",
        bulkingAdvice: "Allows dedicated muscle group training with an emphasis on exercise variety.",
        cuttingAdvice: "Can be used during a calorie deficit, although training volume may need to be reduced.",
        icon: "figure.arms.open",
        days: [
            PresetDay(
                weekday: 2,
                name: "Chest Day",
                exercises: [
                    PresetExercise(
                        name: "Barbell Bench Press",
                        sets: 3,
                        reps: 8
                    ),
                    PresetExercise(
                        name: "Incline Dumbbell Press",
                        sets: 3,
                        reps: 10
                    ),
                    PresetExercise(
                        name: "Cable Fly",
                        sets: 3,
                        reps: 12
                    ),
                    PresetExercise(
                        name: "Push-Up",
                        sets: 3,
                        reps: 12
                    )
                ]
            ),
            PresetDay(
                weekday: 3,
                name: "Back Day",
                exercises: [
                    PresetExercise(
                        name: "Lat Pulldown",
                        sets: 3,
                        reps: 10
                    ),
                    PresetExercise(
                        name: "Barbell Row",
                        sets: 3,
                        reps: 8
                    ),
                    PresetExercise(
                        name: "Seated Cable Row",
                        sets: 3,
                        reps: 10
                    ),
                    PresetExercise(
                        name: "Single-Arm Dumbbell Row",
                        sets: 3,
                        reps: 10
                    )
                ]
            ),
            PresetDay(
                weekday: 4,
                name: "Leg Day",
                exercises: legExercises
            ),
            PresetDay(
                weekday: 5,
                name: "Shoulder Day",
                exercises: [
                    PresetExercise(
                        name: "Dumbbell Shoulder Press",
                        sets: 3,
                        reps: 10
                    ),
                    PresetExercise(
                        name: "Dumbbell Lateral Raise",
                        sets: 3,
                        reps: 12
                    ),
                    PresetExercise(
                        name: "Reverse Fly",
                        sets: 3,
                        reps: 12
                    ),
                    PresetExercise(
                        name: "Face Pull",
                        sets: 3,
                        reps: 12
                    )
                ]
            ),
            PresetDay(
                weekday: 6,
                name: "Arm Day",
                exercises: [
                    PresetExercise(
                        name: "Dumbbell Bicep Curl",
                        sets: 3,
                        reps: 10
                    ),
                    PresetExercise(
                        name: "Hammer Curl",
                        sets: 3,
                        reps: 12
                    ),
                    PresetExercise(
                        name: "Tricep Pushdown",
                        sets: 3,
                        reps: 12
                    ),
                    PresetExercise(
                        name: "Overhead Tricep Extension",
                        sets: 3,
                        reps: 12
                    ),
                    PresetExercise(
                        name: "Wrist Curl",
                        sets: 2,
                        reps: 15
                    )
                ]
            ),
            PresetDay(
                weekday: 7,
                name: "Rest Day",
                exercises: []
            ),
            PresetDay(
                weekday: 1,
                name: "Rest Day",
                exercises: []
            )
        ]
    )
}
