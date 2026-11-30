import Foundation
import SwiftData

@Model
final class HabitCompletion {
    // always stored as the start of the day so one day = one completion.
    var date: Date
    var habit: Habit?

    init(date: Date, habit: Habit? = nil) {
        self.date = Calendar.current.startOfDay(for: date)
        self.habit = habit
    }
}
