// Stores an exercise from the original exercise logging system

import Foundation
import SwiftData

@Model
class Exercise {
    var id: UUID
    var name: String
    var duration: Int
    var muscleGroups: [String]
    var date: Date

    // Initializes the exercise with the supplied values
    init(name: String, duration: Int,
         muscleGroups: [String], date: Date) {
        self.id = UUID()
        self.name = name
        self.duration = duration
        self.muscleGroups = muscleGroups
        self.date = date
    }
}