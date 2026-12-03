import Foundation
import SwiftData

// A note attached to one habit on one day, independent of completion,
// so you can explain a skipped day too
@Model
final class HabitNote {
    // stored as the start of the day.
    var date: Date
    var text: String
    var habit: Habit?

    init(date: Date, text: String, habit: Habit? = nil) {
        self.date = Calendar.current.startOfDay(for: date)
        self.text = text
        self.habit = habit
    }
}
