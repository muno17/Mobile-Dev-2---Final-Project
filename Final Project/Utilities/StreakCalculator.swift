import Foundation

enum StreakCalculator {

    // consecutive days ending today. If today isn't done yet,
    // the streak still counts through yesterday.
    static func currentStreak(dates: [Date], today: Date = .now,
                              calendar: Calendar = .current) -> Int {
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: today)

        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }

        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    static func longestStreak(dates: [Date], calendar: Calendar = .current) -> Int {
        let sorted = Set(dates.map { calendar.startOfDay(for: $0) }).sorted()
        var longest = 0
        var current = 0
        var previous: Date?

        for day in sorted {
            if let previous,
               let next = calendar.date(byAdding: .day, value: 1, to: previous),
               next == day {
                current += 1
            } else {
                current = 1
            }
            longest = max(longest, current)
            previous = day
        }
        return longest
    }
}
