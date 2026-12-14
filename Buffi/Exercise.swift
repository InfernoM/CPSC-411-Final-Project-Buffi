import Foundation

struct Exercise: Identifiable {
    let id = UUID()
    var name: String
    var duration: Int
    var muscleGroups: [String]
    var date: Date
}