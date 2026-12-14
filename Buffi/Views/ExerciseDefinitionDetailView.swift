import SwiftUI
import UIKit

struct ExerciseDefinitionDetailView: View {

    let exercise: ExerciseDefinition

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                exerciseImage

                Text(exercise.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)

                HStack {
                    Label(
                        exercise.category,
                        systemImage: exercise.isCardio
                            ? "figure.run"
                            : "dumbbell.fill"
                    )

                    Spacer()

                    Text(exercise.equipment)
                }
                .font(.subheadline)
                .foregroundStyle(.blue)

                if !exercise.isCardio {

                    muscleSection(
                        title: "Primary Muscles",
                        muscles: exercise.primaryMuscles,
                        color: .red
                    )

                    muscleSection(
                        title: "Secondary Muscles",
                        muscles: exercise.secondaryMuscles,
                        color: .orange
                    )
                }

                VStack(alignment: .leading, spacing: 12) {

                    Text("Instructions")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(exercise.instructions)
                        .foregroundStyle(.secondary)
                        .lineSpacing(5)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(white: 0.10))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding()
        }
        .navigationTitle("Exercise Details")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
    }

    private var exerciseImage: some View {
        VStack(spacing: 15) {

            if !exercise.imageName.isEmpty,
               UIImage(named: exercise.imageName) != nil {

                Image(exercise.imageName)
                    .resizable()
                    .scaledToFit()

            } else {

                Image(systemName:
                    exercise.isCardio
                    ? "figure.run"
                    : "dumbbell.fill"
                )
                .font(.system(size: 75))
                .foregroundStyle(.blue)

                Text("Exercise Illustration")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 240)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func muscleSection(
        title: String,
        muscles: [String],
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text(title)
                .font(.title2)
                .fontWeight(.bold)

            if muscles.isEmpty {
                Text("None")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(muscles, id: \.self) { muscle in

                    HStack {

                        Circle()
                            .fill(color)
                            .frame(width: 10, height: 10)

                        Text(muscle)
                            .fontWeight(.medium)

                        Spacer()
                    }
                    .padding()
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}
