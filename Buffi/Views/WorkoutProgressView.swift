// Displays the completion progress of a workout

import SwiftUI

struct WorkoutProgressView: View {

    let completed: Int
    let total: Int

    // Calculates the fraction of the goal that has been completed
    private var progress: Double {
        guard total > 0 else {
            return 0
        }

        return Double(completed) / Double(total)
    }

    // Converts workout progress into a rounded percentage
    private var percentage: Int {
        Int((progress * 100).rounded())
    }

    // Builds the interface for workout progress
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack {
                Text("Workout Progress")
                    .font(.headline)

                Spacer()

                Text("\(percentage)%")
                    .font(.headline)
                    .foregroundStyle(.green)
            }

            ProgressView(
                value: progress,
                total: 1
            )
            .tint(.green)
            .scaleEffect(x: 1, y: 2)

            Text("\(completed) of \(total) exercises completed")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .animation(.easeInOut, value: completed)
    }
}
