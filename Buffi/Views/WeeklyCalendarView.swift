import SwiftUI
import SwiftData

struct WeeklyCalendarView: View {

    let routine: WorkoutRoutine

    @Binding var selectedDate: Date

    @Query private var dailyWorkouts: [DailyWorkout]

    private var calendar: Calendar {

        var calendar = Calendar.current
        calendar.firstWeekday = 2

        return calendar
    }

    // MARK: - Week Information

    private var weekDates: [Date] {

        guard let startOfWeek = calendar.dateInterval(
            of: .weekOfYear,
            for: selectedDate
        )?.start else {
            return []
        }

        return (0..<7).compactMap {

            calendar.date(
                byAdding: .day,
                value: $0,
                to: startOfWeek
            )
        }
    }

    private var weekLabel: String {

        guard let first = weekDates.first,
              let last = weekDates.last else {
            return ""
        }

        let start = first.formatted(
            .dateTime.month(.abbreviated).day()
        )

        let end = last.formatted(
            .dateTime.month(.abbreviated)
                .day()
                .year()
        )

        return "\(start) – \(end)"
    }

    private var isCurrentWeek: Bool {

        calendar.isDate(
            selectedDate,
            equalTo: Date(),
            toGranularity: .weekOfYear
        )
    }

    // MARK: - Main View

    var body: some View {

        VStack(spacing: 12) {

            HStack {

                Button {

                    changeWeek(by: -1)

                } label: {

                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundStyle(.blue)
                        .padding(8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Previous week")

                Spacer()

                VStack(spacing: 4) {

                    Text(
                        isCurrentWeek
                            ? "This Week"
                            : weekLabel
                    )
                    .font(.headline)

                    if isCurrentWeek {

                        Text(weekLabel)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Button {

                    changeWeek(by: 1)

                } label: {

                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .foregroundStyle(.blue)
                        .padding(8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next week")
            }

            HStack(spacing: 5) {

                ForEach(weekDates, id: \.self) { date in

                    dayButton(date)
                }
            }

            HStack(spacing: 12) {

                legendItem(
                    icon: "dumbbell.fill",
                    title: "Workout",
                    color: .blue
                )

                legendItem(
                    icon: "figure.run",
                    title: "Cardio",
                    color: .orange
                )

                legendItem(
                    icon: "moon.fill",
                    title: "Rest",
                    color: .gray
                )

                legendItem(
                    icon: "pencil",
                    title: "Custom",
                    color: .purple
                )
            }
        }
        .padding(10)
        .background(Color(white: 0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Change Week

    private func changeWeek(by amount: Int) {

        guard let newDate = calendar.date(
            byAdding: .weekOfYear,
            value: amount,
            to: selectedDate
        ) else {
            return
        }

        withAnimation(.easeInOut(duration: 0.2)) {

            selectedDate = newDate
        }
    }

    // MARK: - Customized Workout

    private func customizedWorkout(
        for date: Date
    ) -> DailyWorkout? {

        dailyWorkouts.first {

            $0.routineID == routine.id &&

            calendar.isDate(
                $0.date,
                inSameDayAs: date
            )
        }
    }

    // MARK: - Exercises for Date

    private func exercises(
        for date: Date
    ) -> [ScheduledExercise] {

        if let custom = customizedWorkout(for: date) {

            return custom.exercises
        }

        let weekday = calendar.component(
            .weekday,
            from: date
        )

        return routine.days.first {
            $0.weekday == weekday
        }?.exercises ?? []
    }

    // MARK: - Day Button

    private func dayButton(
        _ date: Date
    ) -> some View {

        let isSelected = calendar.isDate(
            date,
            inSameDayAs: selectedDate
        )

        let isToday = calendar.isDateInToday(date)

        let isCustomized =
            customizedWorkout(for: date) != nil

        let scheduledExercises = exercises(for: date)

        return Button {

            withAnimation(.easeInOut(duration: 0.2)) {

                selectedDate = date
            }

        } label: {

            VStack(spacing: 8) {

                Text(
                    date.formatted(
                        .dateTime.weekday(.abbreviated)
                    )
                )
                .font(.caption2)
                .foregroundStyle(
                    isSelected
                        ? Color.white
                        : Color.secondary
                )

                Text(
                    "\(calendar.component(.day, from: date))"
                )
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)

                Image(
                    systemName: dayIcon(scheduledExercises)
                )
                .font(.system(size: 12))
                .foregroundStyle(
                    isSelected
                        ? Color.white
                        : dayColor(scheduledExercises)
                )

                Image(systemName: "pencil")
                    .font(.system(size: 9))
                    .foregroundStyle(
                        isSelected
                            ? Color.white
                            : Color.purple
                    )
                    .opacity(isCustomized ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                isSelected
                    ? Color.blue
                    : Color.clear
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isToday
                            ? Color.blue
                            : Color.clear,
                        lineWidth: 1.5
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            date.formatted(date: .complete, time: .omitted)
            + (isCustomized ? ", customized workout" : "")
        )
    }

    // MARK: - Day Icons

    private func dayIcon(
        _ exercises: [ScheduledExercise]
    ) -> String {

        if exercises.isEmpty {

            return "moon.fill"
        }

        if exercises.allSatisfy({
            $0.exercise?.isCardio == true
        }) {

            return "figure.run"
        }

        return "dumbbell.fill"
    }

    // MARK: - Day Colors

    private func dayColor(
        _ exercises: [ScheduledExercise]
    ) -> Color {

        if exercises.isEmpty {

            return .gray
        }

        if exercises.allSatisfy({
            $0.exercise?.isCardio == true
        }) {

            return .orange
        }

        return .blue
    }

    // MARK: - Legend

    private func legendItem(
        icon: String,
        title: String,
        color: Color
    ) -> some View {

        HStack(spacing: 3) {

            Image(systemName: icon)
                .font(.system(size: 9))
                .foregroundStyle(color)

            Text(title)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
        }
    }
}
