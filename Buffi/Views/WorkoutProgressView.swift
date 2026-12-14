import SwiftUI

struct WorkoutProgressView: View {

    let completed: Int
    let total: Int

    private var progress: Double {
        guard total > 0 else {
            return 0
        }

        return Double(completed) / Double(total)
    }

    private var percentage: Int {
        Int((progress * 100).rounded())
    }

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
