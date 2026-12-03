import SwiftUI

struct NoteEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(HabitViewModel.self) private var viewModel

    let habit: Habit
    let date: Date
    @State private var text: String

    init(habit: Habit, date: Date) {
        self.habit = habit
        self.date = date
        _text = State(initialValue: habit.note(on: date))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextEditor(text: $text)
                        .frame(minHeight: 160)
                } header: {
                    Text(date.formatted(date: .complete, time: .omitted))
                } footer: {
                    Text("Add context, like how it went or why you skipped. Leave it empty and save to remove the note.")
                }
            }
            .navigationTitle(habit.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.setNote(text, for: habit, on: date)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
