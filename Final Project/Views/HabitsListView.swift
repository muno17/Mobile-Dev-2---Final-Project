import SwiftUI
import SwiftData

struct HabitsListView: View {
    @Environment(HabitViewModel.self) private var viewModel
    @Query(sort: \Habit.name) private var habits: [Habit]

    @State private var searchText = ""
    @State private var selectedCategory: HabitCategory?
    @State private var showingAddHabit = false
    @State private var habitToDelete: Habit?

    private var filteredHabits: [Habit] {
        habits.filter { habit in
            (selectedCategory == nil || habit.category == selectedCategory) &&
            (searchText.isEmpty || habit.name.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView("No habits yet",
                                           systemImage: "list.bullet",
                                           description: Text("Tap + to create one."))
                } else if filteredHabits.isEmpty {
                    ContentUnavailableView.search
                } else {
                    List(filteredHabits) { habit in
                        NavigationLink(value: habit) {
                            HStack {
                                Image(systemName: habit.iconName)
                                    .foregroundStyle(habit.category.color)
                                    .frame(width: 28)
                                VStack(alignment: .leading) {
                                    Text(habit.name)
                                    Text(habit.category.rawValue)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                habitToDelete = habit
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Habits")
            .navigationDestination(for: Habit.self) { HabitDetailView(habit: $0) }
            .searchable(text: $searchText, prompt: "Search habits")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Category", selection: $selectedCategory) {
                            Text("All").tag(HabitCategory?.none)
                            ForEach(HabitCategory.allCases) { category in
                                Text(category.rawValue).tag(HabitCategory?.some(category))
                            }
                        }
                    } label: {
                        Image(systemName: selectedCategory == nil
                              ? "line.3.horizontal.decrease.circle"
                              : "line.3.horizontal.decrease.circle.fill")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddHabit = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAddHabit) { HabitFormView() }
            .confirmationDialog("Delete this habit?",
                                isPresented: Binding(get: { habitToDelete != nil },
                                                     set: { if !$0 { habitToDelete = nil } }),
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    if let habit = habitToDelete { viewModel.delete(habit) }
                    habitToDelete = nil
                }
            } message: {
                Text("This also deletes its history.")
            }
        }
    }
}
