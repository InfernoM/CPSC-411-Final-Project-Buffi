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
            for: Date()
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

    var body: some View {
        HStack(spacing: 5) {
            ForEach(weekDates, id: \.self) { date in
                dayButton(date)
            }
        }
        .padding(10)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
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
                Text(date.formatted(.dateTime.weekday(.abbreviated)))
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
                        isSelected ? Color.white : dayColor(workoutDay)
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                isSelected ? Color.blue : Color.clear
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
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
