// Displays details for an original exercise log entry

import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise

    // Builds the interface for exercise detail
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(exercise.name)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                Text("Duration: \(exercise.duration) minutes")
                Text("Date: \(exercise.date.formatted(date: .long, time: .omitted))")
                Text("Muscle Groups: \(exercise.muscleGroups.joined(separator: ", "))")
            }
            .font(.system(size: 17))
            .foregroundStyle(.gray)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 30)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Exercise Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
