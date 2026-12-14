// Previews a premade routine before saving it

import SwiftUI
import SwiftData

struct PresetRoutineDetailView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let preset: PresetRoutine

    @State private var expandedDays: Set<Int> = []
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showConfirmation = false
    @State private var activateRoutine = true

    // Sorts the workout days from Monday through Sunday
    private var sortedDays: [PresetDay] {
        preset.days.sorted {
            (($0.weekday + 5) % 7) <
            (($1.weekday + 5) % 7)
        }
    }

    // Builds the interface for preset routine detail
    var body: some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                routineHeader

                weeklySummary

                informationCard(
                    title: "Benefits",
                    text: preset.benefits,
                    icon: "checkmark.seal.fill",
                    color: .green
                )

                Text("Fitness Goals")
                    .font(.title2)
                    .fontWeight(.bold)

                informationCard(
                    title: "Bulking",
                    text: preset.bulkingAdvice,
                    icon: "arrow.up.circle.fill",
                    color: .blue
                )

                informationCard(
                    title: "Cutting",
                    text: preset.cuttingAdvice,
                    icon: "arrow.down.circle.fill",
                    color: .orange
                )

                Text("Weekly Schedule")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Tap a workout day to view its exercises.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ForEach(sortedDays, id: \.weekday) { day in
                    dayCard(day)
                }

                saveSection
            }
            .padding()
        }
        .navigationTitle("Routine Preview")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
        .alert(
            "Add Workout Routine?",
            isPresented: $showConfirmation
        ) {
            Button("Cancel", role: .cancel) {}

            Button("Add Routine") {
                saveRoutine()
            }
        } message: {
            Text(
                activateRoutine
                    ? "This routine will be saved and become your active workout plan."
                    : "This routine will be saved to My Routines."
            )
        }
        .alert(
            "Unable to Save Routine",
            isPresented: $showError
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Routine Header

    // Displays the active routine or the selected routine details
    private var routineHeader: some View {

        VStack(alignment: .leading, spacing: 16) {

            Image(systemName: preset.icon)
                .font(.system(size: 45))
                .foregroundStyle(.blue)

            Text(preset.name)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(preset.description)
                .foregroundStyle(.secondary)

            Label(
                preset.goal,
                systemImage: "target"
            )
            .foregroundStyle(.blue)

            Label(
                preset.difficulty,
                systemImage: "chart.bar.fill"
            )
            .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Weekly Summary

    // Displays summary counts for the week
    private var weeklySummary: some View {

        HStack(spacing: 12) {

            summaryCard(
                title: "Workout Days",
                value: preset.workoutDays,
                icon: "dumbbell.fill",
                color: .blue
            )

            summaryCard(
                title: "Rest Days",
                value: preset.restDays,
                icon: "moon.fill",
                color: .gray
            )
        }
    }

    // Displays a summary value with its label
    private func summaryCard(
        title: String,
        value: Int,
        icon: String,
        color: Color
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text("\(value)")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Information Card

    // Displays information about the routine and its benefits
    private func informationCard(
        title: String,
        text: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)

            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Workout Day

    // Displays a workout day and its scheduled exercises or summary
    private func dayCard(
        _ day: PresetDay
    ) -> some View {

        let isExpanded = expandedDays.contains(day.weekday)

        return VStack(alignment: .leading, spacing: 12) {

            Button {

                withAnimation(.easeInOut) {

                    if isExpanded {
                        expandedDays.remove(day.weekday)
                    } else {
                        expandedDays.insert(day.weekday)
                    }
                }

            } label: {

                HStack(spacing: 15) {

                    Image(systemName:
                        day.exercises.isEmpty
                            ? "moon.fill"
                            : "dumbbell.fill"
                    )
                    .font(.title2)
                    .foregroundStyle(
                        day.exercises.isEmpty
                            ? Color.gray
                            : Color.blue
                    )
                    .frame(width: 40)

                    VStack(alignment: .leading, spacing: 5) {

                        Text(weekdayName(day.weekday))
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(day.name)
                            .font(.headline)
                            .foregroundStyle(.primary)

                        Text(
                            day.exercises.isEmpty
                                ? "No exercises scheduled"
                                : "\(day.exercises.count) exercises"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if !day.exercises.isEmpty {

                        Image(systemName:
                            isExpanded
                                ? "chevron.up"
                                : "chevron.down"
                        )
                        .foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(day.exercises.isEmpty)

            if isExpanded {

                ForEach(
                    Array(day.exercises.enumerated()),
                    id: \.offset
                ) { index, exercise in

                    Divider()

                    HStack(alignment: .top) {

                        Text("\(index + 1).")
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 5) {

                            Text(exercise.name)
                                .font(.subheadline)
                                .fontWeight(.medium)

                            if exercise.duration > 0 {

                                Text("\(exercise.duration) minutes")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                            } else {

                                Text(
                                    "\(exercise.sets) sets × \(exercise.reps) reps"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()
                    }
                }
            }
        }
        .padding()
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Save Section

    // Displays the options for saving and activating a premade routine
    private var saveSection: some View {

        VStack(spacing: 16) {

            Toggle(
                "Set as Active Routine",
                isOn: $activateRoutine
            )
            .tint(.green)
            .padding()
            .background(Color(white: 0.10))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {

                showConfirmation = true

            } label: {

                Label(
                    "Use This Routine",
                    systemImage: "plus.circle.fill"
                )
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }

            Text("You can customize this routine after adding it.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Weekday Name

    // Converts a weekday number into its name
    private func weekdayName(
        _ weekday: Int
    ) -> String {

        switch weekday {
        case 1: return "Sunday"
        case 2: return "Monday"
        case 3: return "Tuesday"
        case 4: return "Wednesday"
        case 5: return "Thursday"
        case 6: return "Friday"
        case 7: return "Saturday"
        default: return "Unknown"
        }
    }

    // MARK: - Save Routine

    // Saves a personal copy of the premade routine
    private func saveRoutine() {

        // Attempts the operation and handles any errors
        do {

            _ = try PresetRoutineService.saveRoutine(
                preset: preset,
                activate: activateRoutine,
                context: modelContext
            )

            dismiss()

        } catch {

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
