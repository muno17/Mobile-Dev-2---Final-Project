import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: \Habit.createdAt) private var habits: [Habit]

    @State private var displayedMonth = Self.monthStart(of: .now)
    @State private var selectedDate = Calendar.current.startOfDay(for: .now)

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private static func monthStart(of date: Date) -> Date {
        Calendar.current.dateInterval(of: .month, for: date)?.start ?? date
    }

    private var isCurrentMonth: Bool {
        calendar.isDate(displayedMonth, equalTo: .now, toGranularity: .month)
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let shift = calendar.firstWeekday - 1
        return Array(symbols[shift...] + symbols[..<shift])
    }

    // days of the displayed month, padded with nils so day 1 lands on the right weekday
    private var monthDays: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: displayedMonth),
              let dayCount = calendar.range(of: .day, in: .month, for: displayedMonth)?.count
        else { return [] }

        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7

        var days: [Date?] = Array(repeating: nil, count: leading)
        for offset in 0..<dayCount {
            days.append(calendar.date(byAdding: .day, value: offset, to: interval.start))
        }
        return days
    }

    private func completionFraction(on date: Date) -> Double {
        guard !habits.isEmpty else { return 0 }
        let done = habits.filter { $0.isCompleted(on: date) }.count
        return Double(done) / Double(habits.count)
    }

    private func hasNote(on date: Date) -> Bool {
        habits.contains { !$0.note(on: date).isEmpty }
    }

    private func changeMonth(by value: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newMonth
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthHeader
                    calendarGrid
                    Divider()
                    selectedDaySection
                }
                .padding()
            }
            .navigationTitle("Calendar")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Today") {
                        displayedMonth = Self.monthStart(of: .now)
                        selectedDate = calendar.startOfDay(for: .now)
                    }
                }
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button { changeMonth(by: -1) } label: { Image(systemName: "chevron.left") }
            Spacer()
            Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                .font(.headline)
            Spacer()
            Button { changeMonth(by: 1) } label: { Image(systemName: "chevron.right") }
                .disabled(isCurrentMonth)
        }
    }

    private var calendarGrid: some View {
        VStack(spacing: 8) {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                }
            }
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(monthDays.enumerated()), id: \.offset) { _, day in
                    if let day {
                        DayCell(date: day,
                                fraction: completionFraction(on: day),
                                hasNote: hasNote(on: day),
                                isSelected: calendar.isDate(day, inSameDayAs: selectedDate))
                            .onTapGesture { selectedDate = day }
                    } else {
                        Color.clear.aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
    }

    private var selectedDaySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(selectedDate.formatted(date: .complete, time: .omitted))
                .font(.headline)

            if habits.isEmpty {
                ContentUnavailableView("No habits yet",
                                       systemImage: "calendar",
                                       description: Text("Add a habit from the Today tab first."))
            } else {
                Text(calendar.startOfDay(for: selectedDate) > calendar.startOfDay(for: .now)
                     ? "You can't log future days yet."
                     : "Forgot to log? Check habits off or add notes for this day.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(habits) { habit in
                    HabitRowView(habit: habit, date: selectedDate)
                    Divider()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DayCell: View {
    let date: Date
    let fraction: Double
    let hasNote: Bool
    let isSelected: Bool

    private var isToday: Bool { Calendar.current.isDateInToday(date) }

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.green.opacity(fraction == 0 ? 0 : 0.2 + 0.6 * fraction))
            Circle()
                .stroke(isSelected ? Color.accentColor : .clear, lineWidth: 2)
            Text(date.formatted(.dateTime.day()))
                .font(.subheadline)
                .fontWeight(isToday ? .bold : .regular)
                .foregroundStyle(isToday ? Color.accentColor : .primary)
            if hasNote {
                Circle()
                    .fill(.orange)
                    .frame(width: 5, height: 5)
                    .offset(y: 13)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .contentShape(Circle())
    }
}
