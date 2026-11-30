import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class HabitViewModel {
    var errorMessage: String?
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func addHabit(name: String, iconName: String, category: HabitCategory) {
        context.insert(Habit(name: name, iconName: iconName, category: category))
        save()
    }

    func update(_ habit: Habit, name: String, iconName: String, category: HabitCategory) {
        habit.name = name
        habit.iconName = iconName
        habit.category = category
        save()
    }

    func delete(_ habit: Habit) {
        context.delete(habit)
        save()
    }

    /// Marks the habit done for a day, or undoes it if already done.
    func toggle(_ habit: Habit, on date: Date = .now) {
        if let existing = habit.completions.first(where: {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }) {
            context.delete(existing)
        } else {
            context.insert(HabitCompletion(date: date, habit: habit))
        }
        save()
    }

    private func save() {
        do {
            try context.save()
        } catch {
            errorMessage = "Your changes could not be saved: \(error.localizedDescription)"
        }
    }
}
