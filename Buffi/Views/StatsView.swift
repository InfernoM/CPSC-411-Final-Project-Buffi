import SwiftUI

struct StatsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                Text("This Week")
                    .font(.title2)
                    .fontWeight(.bold)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Weekly Muscle Coverage")
                        .font(.headline)

                    Text("0 / \(MuscleGroup.allCases.count)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(.blue)

                    Text("Muscle groups meeting your weekly goal")
                        .foregroundStyle(.secondary)

                    ProgressView(value: 0, total: 1)
                        .tint(.blue)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(white: 0.10))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Text("Muscle Groups")
                    .font(.title2)
                    .fontWeight(.bold)

                ForEach(MuscleGroup.allCases) { muscle in
                    muscleRow(muscle)
                }
            }
            .padding()
        }
        .navigationTitle("Statistics")
        .background(Color.black.ignoresSafeArea())
    }

    private func muscleRow(
        _ muscle: MuscleGroup
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(muscle.rawValue)
                    .fontWeight(.medium)

                Spacer()

                Text("0 / 2 days")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: 0, total: 2)
                .tint(.green)
        }
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
