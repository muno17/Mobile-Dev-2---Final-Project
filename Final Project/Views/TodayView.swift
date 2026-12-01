import SwiftUI
import SwiftData

struct TodayView: View {
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @State private var showingAddHabit = false

    private var completedCount: Int {
        habits.filter { $0.isCompleted(on: .now) }.count
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView {
                        Label("No habits yet", systemImage: "checklist")
                    } description: {
                        Text("Add your first habit to start building a streak.")
                    } actions: {
                        Button("Add Habit") { showingAddHabit = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        Section {
                            ProgressHeader(completed: completedCount, total: habits.count)
                        }
                        Section(Date.now.formatted(.dateTime.weekday(.wide).month().day())) {
                            ForEach(habits) { habit in
                                HabitRowView(habit: habit)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddHabit = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAddHabit) { HabitFormView() }
        }
    }
}
