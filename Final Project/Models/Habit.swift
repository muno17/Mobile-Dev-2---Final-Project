import Foundation
import SwiftData

@Model
final class Habit {
    var name: String
    var iconName: String
    var categoryRaw: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
    var completions: [HabitCompletion] = []

    @Relationship(deleteRule: .cascade, inverse: \HabitNote.habit)
    var notes: [HabitNote] = []

    init(name: String, iconName: String, category: HabitCategory) {
        self.name = name
        self.iconName = iconName
        self.categoryRaw = category.rawValue
        self.createdAt = .now
    }

    var category: HabitCategory {
        get { HabitCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    func isCompleted(on date: Date) -> Bool {
        completions.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    func note(on date: Date) -> String {
        notes.first { Calendar.current.isDate($0.date, inSameDayAs: date) }?.text ?? ""
    }

    var currentStreak: Int {
        StreakCalculator.currentStreak(dates: completions.map(\.date))
    }

    var longestStreak: Int {
        StreakCalculator.longestStreak(dates: completions.map(\.date))
    }
}
