import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \Habit.name) private var habits: [Habit]

    private struct DayCount: Identifiable {
        let date: Date
        let count: Int
        var id: Date { date }
    }

    /// Habits completed per day for the last 7 days.
    private var weekData: [DayCount] {
        let today = Calendar.current.startOfDay(for: .now)
        return (0..<7).reversed().compactMap { offset in
            guard let day = Calendar.current.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return DayCount(date: day, count: habits.filter { $0.isCompleted(on: day) }.count)
        }
    }

    private var weeklyRate: Int {
        guard !habits.isEmpty else { return 0 }
        let done = weekData.reduce(0) { $0 + $1.count }
        return Int(Double(done) / Double(habits.count * 7) * 100)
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
                        Section("This week") {
                            Text("\(weeklyRate)% completion rate")
                                .font(.headline)
                            Chart(weekData) { item in
                                BarMark(x: .value("Day", item.date, unit: .day),
                                        y: .value("Completed", item.count))
                                    .foregroundStyle(.green)
                            }
                            .chartYScale(domain: 0...max(habits.count, 1))
                            .frame(height: 200)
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
