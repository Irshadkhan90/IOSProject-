import SwiftUI
import SwiftData

struct GoalRowView: View {
    @Environment(\.modelContext) private var context
    let goal: Goal

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: goal.icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(Color(hex: goal.colorHex))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(goal.name)
                    .font(.headline)
                Text("\(goal.todayCount)/\(goal.dailyTarget) \(goal.unit)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if goal.currentStreak > 0 {
                HStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("\(goal.currentStreak)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.orange)
                }
            }

            Button {
                incrementToday()
            } label: {
                Image(systemName: goal.isCompletedToday ? "checkmark.circle.fill" : "plus.circle.fill")
                    .font(.title)
                    .foregroundStyle(goal.isCompletedToday ? .green : .blue)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func incrementToday() {
        if let record = goal.todayRecord {
            record.increment()
        } else {
            let record = GoalRecord(date: .now, count: 1, goal: goal)
            context.insert(record)
        }
        try? context.save()
    }
}
