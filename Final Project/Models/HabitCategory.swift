import SwiftUI

enum HabitCategory: String, CaseIterable, Identifiable {
    case health = "Health"
    case fitness = "Fitness"
    case learning = "Learning"
    case mindfulness = "Mindfulness"
    case productivity = "Productivity"
    case other = "Other"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .health: .green
        case .fitness: .orange
        case .learning: .blue
        case .mindfulness: .purple
        case .productivity: .teal
        case .other: .gray
        }
    }
}

enum HabitIcons {
    static let all = [
        "drop.fill", "figure.run", "book.fill", "bed.double.fill",
        "leaf.fill", "brain.head.profile", "pencil", "fork.knife",
        "dumbbell.fill", "sun.max.fill", "moon.fill", "heart.fill"
    ]
}
