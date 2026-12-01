import SwiftUI

struct HabitRowView: View {
    @Environment(HabitViewModel.self) private var viewModel
    let habit: Habit

    var body: some View {
        let done = habit.isCompleted(on: .now)

        HStack(spacing: 12) {
            Image(systemName: habit.iconName)
                .font(.title3)
                .foregroundStyle(habit.category.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.headline)
                    .strikethrough(done)
                if habit.currentStreak > 0 {
                    Label("\(habit.currentStreak) day streak", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            Spacer()

            Button {
                withAnimation(.snappy) { viewModel.toggle(habit) }
            } label: {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.title)
                    .foregroundStyle(done ? .green : .secondary)
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.success, trigger: done)
        }
        .padding(.vertical, 4)
    }
}
