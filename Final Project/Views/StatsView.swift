import SwiftUI
import SwiftData
import Charts

enum StatsRange: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"
    case year = "Year"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: return "Last 7 days"
        case .month: return "Last 30 days"
        case .year: return "Last 12 months"
        }
    }
}

struct StatsView: View {
    @Query(sort: \Habit.name) private var habits: [Habit]
    @State private var range: StatsRange = .week

    private let calendar = Calendar.current

    private struct Bucket: Identifiable {
        let start: Date
        let rate: Double
        var id: Date { start }
    }

    private var today: Date { calendar.startOfDay(for: .now) }

    private var tomorrow: Date {
        calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    // first day included in the selected range.
    private var rangeStart: Date {
        switch range {
        case .week:
            return calendar.date(byAdding: .day, value: -6, to: today) ?? today
        case .month:
            return calendar.date(byAdding: .day, value: -29, to: today) ?? today
        case .year:
            let thisMonth = calendar.dateInterval(of: .month, for: today)?.start ?? today
            return calendar.date(byAdding: .month, value: -11, to: thisMonth) ?? thisMonth
        }
    }

    private func days(from start: Date, to end: Date) -> Int {
        max(calendar.dateComponents([.day], from: start, to: end).day ?? 1, 1)
    }


    private func completions(of habit: Habit, from start: Date, to end: Date) -> Int {
        habit.completions.filter { $0.date >= start && $0.date < end }.count
    }

    private func rate(from start: Date, to end: Date) -> Double {
        guard !habits.isEmpty else { return 0 }
        let done = habits.reduce(0) { $0 + completions(of: $1, from: start, to: end) }
        return Double(done) / Double(habits.count * days(from: start, to: end))
    }

    // one bar per day (week, month) or per calendar month (year)
    private var buckets: [Bucket] {
        switch range {
        case .week, .month:
            let count = range == .week ? 7 : 30
            return (0..<count).reversed().compactMap { offset in
                guard let day = calendar.date(byAdding: .day, value: -offset, to: today),
                      let next = calendar.date(byAdding: .day, value: 1, to: day)
                else { return nil }
                return Bucket(start: day, rate: rate(from: day, to: next))
            }
        case .year:
            return (0..<12).compactMap { index in
                guard let monthStart = calendar.date(byAdding: .month, value: index, to: rangeStart),
                      let nextMonth = calendar.date(byAdding: .month, value: 1, to: monthStart)
                else { return nil }
                // The current month only counts days up to today.
                return Bucket(start: monthStart, rate: rate(from: monthStart, to: min(nextMonth, tomorrow)))
            }
        }
    }

    private var periodRate: Double { rate(from: rangeStart, to: tomorrow) }

    private var totalCheckIns: Int {
        habits.reduce(0) { $0 + completions(of: $1, from: rangeStart, to: tomorrow) }
    }

    private var totalDays: Int { days(from: rangeStart, to: tomorrow) }

    private var xAxisValues: AxisMarkValues {
        switch range {
        case .week: return .stride(by: .day)
        case .month: return .stride(by: .day, count: 7)
        case .year: return .stride(by: .month)
        }
    }

    private var xLabelFormat: Date.FormatStyle {
        switch range {
        case .week: return .dateTime.weekday(.abbreviated)
        case .month: return .dateTime.month(.abbreviated).day()
        case .year: return .dateTime.month(.narrow)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView("No stats yet",
                                           systemImage: "chart.bar",
                                           description: Text("Add and complete some habits to see your progress."))
                } else {
                    List {
                        Section {
                            Picker("Range", selection: $range) {
                                ForEach(StatsRange.allCases) { Text($0.rawValue).tag($0) }
                            }
                            .pickerStyle(.segmented)
                        }

                        Section(range.title) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(periodRate.formatted(.percent.precision(.fractionLength(0)))) completion rate")
                                    .font(.headline)
                                Text("\(totalCheckIns) check-ins across \(totalDays) days")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Chart(buckets) { bucket in
                                BarMark(x: .value("Date", bucket.start, unit: range == .year ? .month : .day),
                                        y: .value("Completion", bucket.rate))
                                    .foregroundStyle(.green)
                            }
                            .chartYScale(domain: 0...1)
                            .chartYAxis {
                                AxisMarks(values: [0, 0.5, 1]) { value in
                                    AxisGridLine()
                                    AxisValueLabel {
                                        if let rate = value.as(Double.self) {
                                            Text(rate, format: .percent)
                                        }
                                    }
                                }
                            }
                            .chartXAxis {
                                AxisMarks(values: xAxisValues) { _ in
                                    AxisGridLine()
                                    AxisTick()
                                    AxisValueLabel(format: xLabelFormat)
                                }
                            }
                            .frame(height: 200)
                        }

                        Section("By habit (\(range.title.lowercased()))") {
                            ForEach(habits.sorted {
                                completions(of: $0, from: rangeStart, to: tomorrow) >
                                completions(of: $1, from: rangeStart, to: tomorrow)
                            }) { habit in
                                HStack {
                                    Label(habit.name, systemImage: habit.iconName)
                                    Spacer()
                                    Text("\(completions(of: habit, from: rangeStart, to: tomorrow)) of \(totalDays) days")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        Section("Top streaks") {
                            ForEach(habits.sorted { $0.currentStreak > $1.currentStreak }.prefix(5)) { habit in
                                HStack {
                                    Label(habit.name, systemImage: habit.iconName)
                                    Spacer()
                                    Text("\(habit.currentStreak) days").foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Stats")
        }
    }
}
