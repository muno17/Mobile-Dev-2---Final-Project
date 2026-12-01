import SwiftUI

// used for both adding (habit == nil) and editing a habit.
struct HabitFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(HabitViewModel.self) private var viewModel

    let habit: Habit?

    @State private var name: String
    @State private var category: HabitCategory
    @State private var iconName: String
    @State private var validationMessage: String?

    init(habit: Habit? = nil) {
        self.habit = habit
        _name = State(initialValue: habit?.name ?? "")
        _category = State(initialValue: habit?.category ?? .health)
        _iconName = State(initialValue: habit?.iconName ?? HabitIcons.all[0])
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("e.g. Drink water", text: $name)
                    if let validationMessage {
                        Text(validationMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(HabitCategory.allCases) { Text($0.rawValue).tag($0) }
                    }
                }

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(HabitIcons.all, id: \.self) { icon in
                            Image(systemName: icon)
                                .font(.title3)
                                .frame(width: 44, height: 44)
                                .background(icon == iconName ? category.color.opacity(0.25) : .clear,
                                            in: RoundedRectangle(cornerRadius: 10))
                                .onTapGesture { iconName = icon }
                        }
                    }
                }
            }
            .navigationTitle(habit == nil ? "New Habit" : "Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                }
            }
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            validationMessage = "Please enter a name for your habit."
            return
        }
        if let habit {
            viewModel.update(habit, name: trimmed, iconName: iconName, category: category)
        } else {
            viewModel.addHabit(name: trimmed, iconName: iconName, category: category)
        }
        dismiss()
    }
}
