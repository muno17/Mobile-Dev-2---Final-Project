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
        // health & food
        "drop.fill", "fork.knife", "carrot.fill", "pills.fill", "bed.double.fill", "lungs.fill",
        // exercise
        "figure.run", "figure.walk", "bicycle", "figure.pool.swim", "figure.hiking", "dumbbell.fill",
        "figure.yoga", "figure.mind.and.body", "sportscourt.fill", "soccerball", "basketball.fill", "flame.fill",
        // learning & work
        "book.fill", "graduationcap.fill", "pencil", "laptopcomputer", "brain.head.profile", "timer",
        // creative & fun
        "music.note", "guitars.fill", "paintbrush.fill", "camera.fill", "gamecontroller.fill", "sparkles",
        // home & social
        "house.fill", "dollarsign.circle.fill", "pawprint.fill", "person.2.fill", "phone.fill", "cup.and.saucer.fill",
        // daily routine
        "leaf.fill", "sun.max.fill", "moon.fill", "heart.fill", "shower.fill", "hands.sparkles.fill"
    ]
}

