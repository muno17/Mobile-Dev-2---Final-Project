import SwiftUI
import SwiftData

@main
struct HabitTrackerApp: App {
    private let container: ModelContainer
    @State private var viewModel: HabitViewModel

    init() {
        do {
            let container = try ModelContainer(for: Habit.self, HabitCompletion.self, HabitNote.self)
            self.container = container
            _viewModel = State(initialValue: HabitViewModel(context: container.mainContext))
        } catch {
            fatalError("Could not create the data store: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
        }
        .modelContainer(container)
    }
}
