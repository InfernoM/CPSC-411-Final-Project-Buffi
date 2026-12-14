// Stores exercise library information and targeted muscles

import Foundation
import SwiftData

@Model
class ExerciseDefinition {
    var id: UUID
    var name: String
    var primaryMuscles: [String]
    var secondaryMuscles: [String]
    var equipment: String
    var category: String
    var instructions: String
    var imageName: String

    // Initializes the exercise definition with the supplied values
    init(
        name: String,
        primaryMuscles: [String] = [],
        secondaryMuscles: [String] = [],
        equipment: String = "",
        category: String = "Strength",
        instructions: String = "",
        imageName: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.primaryMuscles = primaryMuscles
        self.secondaryMuscles = secondaryMuscles
        self.equipment = equipment
        self.category = category
        self.instructions = instructions
        self.imageName = imageName
    }

    // Checks whether the exercise is a cardio activity
    var isCardio: Bool {
        category == "Cardio"
    }
}
