import SwiftUI

struct HabitDetailView: View {
    @Environment(HabitViewModel.self) private var viewModel
    let habit: Habit
    @State private var showingEdit = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    // last 28 days, oldest first
    private var days: [Date] {
        let today = Calendar.current.startOfDay(for: .now)
        return (0..<28).reversed().compactMap {
            Calendar.current.date(byAdding: .day, value: -$0, to: today)
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack(spacing: 12) {
                    StatCard(title: "Current", value: "\(habit.currentStreak)", symbol: "flame.fill", tint: .orange)
                    StatCard(title: "Best", value: "\(habit.longestStreak)", symbol: "trophy.fill", tint: .yellow)
                    StatCard(title: "Total", value: "\(habit.completions.count)", symbol: "checkmark.seal.fill", tint: .green)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Last 28 days").font(.headline)
                    Text("Tap a day to mark or unmark it.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    LazyVGrid(columns: columns, spacing: 6) {
                        ForEach(days, id: \.self) { day in
                            let done = habit.isCompleted(on: day)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(done ? habit.category.color : Color.gray.opacity(0.2))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    Text(day.formatted(.dateTime.day()))
                                        .font(.caption2)
                                        .foregroundStyle(done ? .white : .secondary)
                                }
                                .onTapGesture { viewModel.toggle(habit, on: day) }
                        }
                    }
                }

                if !habit.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes").font(.headline)
                        ForEach(habit.notes.sorted { $0.date > $1.date }) { note in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(note.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(note.text)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
        }
        .navigationTitle(habit.name)
        .toolbar {
            Button("Edit") { showingEdit = true }
        }
        .sheet(isPresented: $showingEdit) { HabitFormView(habit: habit) }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: symbol).foregroundStyle(tint)
            Text(value).font(.title2.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
    }
}
