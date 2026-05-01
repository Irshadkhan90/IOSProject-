import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(filter: #Predicate<Goal> { !$0.isArchived },
           sort: \Goal.createdAt)
    private var goals: [Goal]

    private var last30Days: [Date] {
        Date.lastNDays(30)
    }

    var body: some View {
        NavigationStack {
            List {
                // Streak summary
                if let bestStreak = goals.map(\.currentStreak).max(), bestStreak > 0 {
                    Section {
                        HStack {
                            Image(systemName: "flame.fill")
                                .foregroundStyle(.orange)
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Best Active Streak")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text("\(bestStreak) days")
                                    .font(.title3.bold())
                            }
                        }
                    }
                }

                // Day-by-day history
                Section("Last 30 Days") {
                    ForEach(last30Days, id: \.self) { date in
                        DayRow(date: date, goals: goals)
                    }
                }
            }
            .navigationTitle("History")
        }
    }
}

private struct DayRow: View {
    let date: Date
    let goals: [Goal]

    private var completedCount: Int {
        goals.filter { goal in
            goal.records.contains { record in
                Calendar.current.isDate(record.date, inSameDayAs: date) &&
                record.count >= goal.dailyTarget
            }
        }.count
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(isToday ? "Today" : date.shortDisplay)
                    .font(.body.weight(isToday ? .semibold : .regular))
                Text("\(completedCount)/\(goals.count) goals")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 4) {
                ForEach(goals) { goal in
                    Circle()
                        .fill(goalCompleted(goal, on: date) ? Color(hex: goal.colorHex) : Color(.systemGray4))
                        .frame(width: 10, height: 10)
                }
            }
        }
    }

    private func goalCompleted(_ goal: Goal, on date: Date) -> Bool {
        goal.records.contains { record in
            Calendar.current.isDate(record.date, inSameDayAs: date) &&
            record.count >= goal.dailyTarget
        }
    }
}
