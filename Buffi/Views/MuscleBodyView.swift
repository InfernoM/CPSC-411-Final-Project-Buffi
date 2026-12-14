// Draws reusable front and back muscle diagrams

import SwiftUI

struct MuscleBodyView: View {

    let primaryMuscles: [String]
    let secondaryMuscles: [String]

    var primaryColor: Color = .red
    var secondaryColor: Color = .orange
    var otherColor: Color = Color(white: 0.48)

    var primaryLabel: String = "Primary"
    var secondaryLabel: String = "Secondary"
    var otherLabel: String = "Other"

    // Builds the interface for muscle body
    var body: some View {
        VStack(spacing: 20) {

            HStack(spacing: 12) {

                VStack(spacing: 8) {
                    bodyDiagram(isFront: true)

                    Text("FRONT")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 8) {
                    bodyDiagram(isFront: false)

                    Text("BACK")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 15) {
                legendItem(
                    title: primaryLabel,
                    color: primaryColor
                )

                legendItem(
                    title: secondaryLabel,
                    color: secondaryColor
                )

                legendItem(
                    title: otherLabel,
                    color: otherColor
                )
            }
        }
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Body Diagram

    // Draws the body outline and highlights its muscle regions
    private func bodyDiagram(
        isFront: Bool
    ) -> some View {

        Canvas { context, size in

            let scale = min(
                size.width / 180,
                size.height / 340
            )

            var drawing = context

            drawing.translateBy(
                x: (size.width - 180 * scale) / 2,
                y: (size.height - 340 * scale) / 2
            )

            drawing.scaleBy(
                x: scale,
                y: scale
            )

            // Head

            let head = Path(
                ellipseIn: CGRect(
                    x: 72,
                    y: 2,
                    width: 36,
                    height: 46
                )
            )

            drawing.fill(
                head,
                with: .color(Color(white: 0.35))
            )

            // Body outline

            let outline = polygon([
                (80, 42), (100, 42),
                (106, 51), (126, 51),
                (141, 69), (143, 108),
                (153, 161), (145, 184),
                (134, 183), (128, 164),
                (116, 119), (116, 143),
                (129, 182), (125, 235),
                (121, 246), (130, 279),
                (123, 314), (135, 325),
                (135, 333), (108, 333),
                (103, 318), (99, 260),
                (91, 181), (89, 181),
                (81, 260), (77, 318),
                (72, 333), (45, 333),
                (45, 325), (57, 314),
                (50, 279), (59, 246),
                (55, 235), (51, 182),
                (64, 143), (64, 119),
                (52, 164), (46, 183),
                (35, 184), (27, 161),
                (37, 108), (39, 69),
                (54, 51), (74, 51)
            ])

            drawing.fill(
                outline,
                with: .color(Color(white: 0.28))
            )

            drawing.stroke(
                outline,
                with: .color(Color(white: 0.45)),
                lineWidth: 1
            )

            // Draw muscle regions

            let regions = isFront
                ? frontMuscles
                : backMuscles

            // Processes each item in the collection
            for region in regions {

                let shape = polygon(region.points)

                drawing.fill(
                    shape,
                    with: .color(
                        muscleColor(region.name)
                    )
                )

                drawing.stroke(
                    shape,
                    with: .color(Color(white: 0.15)),
                    lineWidth: 1.5
                )

                if region.mirrored {

                    let mirroredPoints = region.points.map {
                        (180 - $0.0, $0.1)
                    }

                    let mirroredShape = polygon(
                        mirroredPoints
                    )

                    drawing.fill(
                        mirroredShape,
                        with: .color(
                            muscleColor(region.name)
                        )
                    )

                    drawing.stroke(
                        mirroredShape,
                        with: .color(Color(white: 0.15)),
                        lineWidth: 1.5
                    )
                }
            }
        }
        .aspectRatio(
            180.0 / 340.0,
            contentMode: .fit
        )
        .accessibilityHidden(true)
    }

    // MARK: - Muscle Colors

    // Chooses the highlight color for a muscle group
    private func muscleColor(
        _ muscle: String
    ) -> Color {

        if primaryMuscles.contains(muscle) {
            return primaryColor
        }

        if secondaryMuscles.contains(muscle) {
            return secondaryColor
        }

        return otherColor
    }

    // MARK: - Shape Helper

    // Creates a closed drawing path from a list of points
    private func polygon(
        _ points: [(CGFloat, CGFloat)]
    ) -> Path {

        var path = Path()

        // Checks that the required values are available before continuing
        guard let first = points.first else {
            return path
        }

        path.move(
            to: CGPoint(
                x: first.0,
                y: first.1
            )
        )

        // Processes each item in the collection
        for point in points.dropFirst() {

            path.addLine(
                to: CGPoint(
                    x: point.0,
                    y: point.1
                )
            )
        }

        path.closeSubpath()

        return path
    }

    // MARK: - Legend

    // Displays a legend entry explaining a color or icon
    private func legendItem(
        title: String,
        color: Color
    ) -> some View {

        HStack(spacing: 5) {

            Circle()
                .fill(color)
                .frame(width: 10, height: 10)

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Muscle Region Structure

    private struct MuscleRegion {

        let name: String
        let points: [(CGFloat, CGFloat)]
        var mirrored: Bool = true
    }

    // MARK: - Front Muscles

    // Defines the muscle shapes on the front of the body
    private var frontMuscles: [MuscleRegion] {

        [
            MuscleRegion(
                name: "Shoulders",
                points: [
                    (65, 55),
                    (54, 53),
                    (43, 65),
                    (42, 73),
                    (49, 84),
                    (63, 76)
                ]
            ),

            MuscleRegion(
                name: "Chest",
                points: [
                    (68, 56),
                    (79, 54),
                    (88, 60),
                    (88, 83),
                    (74, 85),
                    (61, 76)
                ]
            ),

            MuscleRegion(
                name: "Biceps",
                points: [
                    (48, 85),
                    (60, 80),
                    (58, 99),
                    (57, 112),
                    (44, 119),
                    (42, 104)
                ]
            ),

            MuscleRegion(
                name: "Forearms",
                points: [
                    (43, 122),
                    (56, 116),
                    (48, 153),
                    (37, 169),
                    (31, 164)
                ]
            ),

            MuscleRegion(
                name: "Abs",
                points: [
                    (76, 87),
                    (88, 87),
                    (88, 102),
                    (74, 102)
                ]
            ),

            MuscleRegion(
                name: "Abs",
                points: [
                    (74, 105),
                    (88, 105),
                    (88, 120),
                    (72, 120)
                ]
            ),

            MuscleRegion(
                name: "Abs",
                points: [
                    (72, 123),
                    (88, 123),
                    (88, 144),
                    (78, 145),
                    (70, 132)
                ]
            ),

            MuscleRegion(
                name: "Quadriceps",
                points: [
                    (63, 157),
                    (87, 165),
                    (83, 204),
                    (73, 239),
                    (58, 235),
                    (54, 204)
                ]
            ),

            MuscleRegion(
                name: "Calves",
                points: [
                    (59, 249),
                    (73, 250),
                    (72, 284),
                    (64, 309),
                    (55, 306)
                ]
            )
        ]
    }

    // MARK: - Back Muscles

    // Defines the muscle shapes on the back of the body
    private var backMuscles: [MuscleRegion] {

        [
            MuscleRegion(
                name: "Shoulders",
                points: [
                    (65, 55),
                    (54, 53),
                    (43, 65),
                    (42, 73),
                    (49, 84),
                    (63, 76)
                ]
            ),

            MuscleRegion(
                name: "Back",
                points: [
                    (66, 57),
                    (88, 48),
                    (88, 83),
                    (73, 91),
                    (60, 79)
                ]
            ),

            MuscleRegion(
                name: "Back",
                points: [
                    (64, 83),
                    (73, 94),
                    (88, 86),
                    (88, 137),
                    (72, 121)
                ]
            ),

            MuscleRegion(
                name: "Triceps",
                points: [
                    (48, 85),
                    (60, 80),
                    (57, 112),
                    (44, 119),
                    (42, 104)
                ]
            ),

            MuscleRegion(
                name: "Forearms",
                points: [
                    (43, 122),
                    (56, 116),
                    (48, 153),
                    (37, 169),
                    (31, 164)
                ]
            ),

            MuscleRegion(
                name: "Glutes",
                points: [
                    (64, 139),
                    (77, 134),
                    (88, 145),
                    (88, 169),
                    (73, 177),
                    (59, 164)
                ]
            ),

            MuscleRegion(
                name: "Hamstrings",
                points: [
                    (59, 178),
                    (86, 176),
                    (81, 218),
                    (72, 239),
                    (58, 235),
                    (54, 204)
                ]
            ),

            MuscleRegion(
                name: "Calves",
                points: [
                    (59, 248),
                    (70, 245),
                    (77, 258),
                    (75, 271),
                    (64, 309),
                    (55, 306)
                ]
            )
        ]
    }
}

#Preview {
    MuscleBodyView(
        primaryMuscles: ["Chest"],
        secondaryMuscles: ["Triceps", "Shoulders"]
    )
    .preferredColorScheme(.dark)
    .padding()
}
