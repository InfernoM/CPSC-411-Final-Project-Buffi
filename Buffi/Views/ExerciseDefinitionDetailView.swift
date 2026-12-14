// Displays exercise instructions and targeted muscle groups

import SwiftUI

struct ExerciseDefinitionDetailView: View {

    let exercise: ExerciseDefinition

    // Builds the interface for exercise definition detail
    var body: some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                exerciseHeader

                if exercise.isCardio {

                    cardioIllustration

                } else {

                    Text("Targeted Muscles")
                        .font(.title2)
                        .fontWeight(.bold)

                    MuscleBodyView(
                        primaryMuscles: exercise.primaryMuscles,
                        secondaryMuscles: exercise.secondaryMuscles
                    )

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

                instructionsSection
            }
            .padding()
        }
        .navigationTitle("Exercise Details")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Exercise Header

    // Displays the exercise name, category and equipment
    private var exerciseHeader: some View {

        VStack(alignment: .leading, spacing: 15) {

            Text(exercise.name)
                .font(.largeTitle)
                .fontWeight(.bold)

            Label(
                exercise.category,
                systemImage: exercise.isCardio
                    ? "figure.run"
                    : "dumbbell.fill"
            )
            .font(.subheadline)
            .foregroundStyle(
                exercise.isCardio
                    ? Color.orange
                    : Color.blue
            )

            Label(
                exercise.equipment,
                systemImage: "wrench.and.screwdriver"
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    // MARK: - Cardio Illustration

    // Displays an illustration for a cardio exercise
    private var cardioIllustration: some View {

        VStack(spacing: 20) {

            Image(systemName: cardioIcon)
                .font(.system(size: 85))
                .foregroundStyle(.orange)

            Text("Cardiovascular Exercise")
                .font(.headline)

            Text("Improves cardiovascular fitness and endurance.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(Color(white: 0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // Selects an icon based on the cardio activity
    private var cardioIcon: String {

        switch exercise.name {

        case "Treadmill":
            return "figure.run"

        case "Stationary Bike":
            return "figure.indoor.cycle"

        case "Stair Climber":
            return "figure.stairs"

        case "Elliptical":
            return "figure.elliptical"

        case "Jump Rope":
            return "figure.jumprope"

        default:
            return "heart.fill"
        }
    }

    // MARK: - Muscle Section

    // Lists the primary or secondary muscles targeted by an exercise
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

                    HStack(spacing: 12) {

                        Circle()
                            .fill(color)
                            .frame(
                                width: 12,
                                height: 12
                            )

                        Text(muscle)
                            .fontWeight(.medium)

                        Spacer()
                    }
                    .padding()
                    .background(Color(white: 0.10))
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 12
                        )
                    )
                }
            }
        }
    }

    // MARK: - Instructions

    // Displays instructions for performing the exercise
    private var instructionsSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            Label(
                "Instructions",
                systemImage: "info.circle.fill"
            )
            .font(.title2)
            .fontWeight(.bold)

            Text(exercise.instructions)
                .foregroundStyle(.secondary)
                .lineSpacing(5)
        }
        .padding()
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(Color(white: 0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }
}
