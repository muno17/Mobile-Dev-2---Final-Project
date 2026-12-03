import SwiftUI

// one habit on one day
// defaults to today, the calendar passes a past date
struct HabitRowView: View {
    @Environment(HabitViewModel.self) private var viewModel
    let habit: Habit
    var date: Date = .now
    @State private var showingNote = false

    private var isFuture: Bool {
        Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: .now)
    }

    var body: some View {
        let done = habit.isCompleted(on: date)
        let note = habit.note(on: date)

        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: habit.iconName)
                    .font(.title3)
                    .foregroundStyle(habit.category.color)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.headline)
                        .strikethrough(done)
                    if Calendar.current.isDateInToday(date), habit.currentStreak > 0 {
                        Label("\(habit.currentStreak) day streak", systemImage: "flame.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }

                Spacer()

                Button {
                    showingNote = true
                } label: {
                    Image(systemName: note.isEmpty ? "square.and.pencil" : "note.text")
                        .font(.title3)
                        .foregroundStyle(note.isEmpty ? Color.secondary : Color.accentColor)
                }
                .buttonStyle(.plain)
                .disabled(isFuture)

                Button {
                    withAnimation(.snappy) { viewModel.toggle(habit, on: date) }
                } label: {
                    Image(systemName: done ? "checkmark.circle.fill" : "circle")
                        .font(.title)
                        .foregroundStyle(done ? .green : .secondary)
                }
                .buttonStyle(.plain)
                .disabled(isFuture)
                .sensoryFeedback(.success, trigger: done)
            }

            if !note.isEmpty {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .padding(.leading, 44)
            }
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showingNote) {
            NoteEditorView(habit: habit, date: date)
        }
    }
}
