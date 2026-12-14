import SwiftUI

struct WeeklyCalendarView: View {

    let routine: WorkoutRoutine

    @Binding var selectedDate: Date

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }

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
            .dateTime.month(.abbreviated).day().year()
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
        }
        .padding(10)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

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

    private func dayButton(_ date: Date) -> some View {

        let isSelected = calendar.isDate(
            date,
            inSameDayAs: selectedDate
        )

        let isToday = calendar.isDateInToday(date)

        let weekday = calendar.component(
            .weekday,
            from: date
        )

        let workoutDay = routine.days.first {
            $0.weekday == weekday
        }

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
                    isSelected ? Color.white : Color.secondary
                )

                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)

                Image(systemName: dayIcon(workoutDay))
                    .font(.system(size: 12))
                    .foregroundStyle(
                        isSelected
                            ? Color.white
                            : dayColor(workoutDay)
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                isSelected ? Color.blue : Color.clear
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isToday ? Color.blue : Color.clear,
                        lineWidth: 1.5
                    )
            }
        }
        .buttonStyle(.plain)
    }

    private func dayIcon(_ day: WorkoutDay?) -> String {

        guard let day = day, !day.isRestDay else {
            return "moon.fill"
        }

        return day.isCardioDay
            ? "figure.run"
            : "dumbbell.fill"
    }

    private func dayColor(_ day: WorkoutDay?) -> Color {

        guard let day = day, !day.isRestDay else {
            return .gray
        }

        return day.isCardioDay ? .orange : .blue
    }
}
