import SwiftUI

struct ProgressHeader: View {
    let completed: Int
    let total: Int

    private var fraction: Double {
        total == 0 ? 0 : Double(completed) / Double(total)
    }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().stroke(.quaternary, lineWidth: 8)
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut, value: fraction)
                Text("\(Int(fraction * 100))%")
                    .font(.caption.bold())
            }
            .frame(width: 64, height: 64)

            VStack(alignment: .leading) {
                Text(completed == total && total > 0 ? "All done today!" : "\(completed) of \(total) done")
                    .font(.headline)
                Text("Keep your streaks alive.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
