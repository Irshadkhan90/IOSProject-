import Foundation
import SwiftData

enum GoalCategory: String, Codable, CaseIterable, Identifiable {
    case exercise = "Exercise"
    case homework = "Homework"
    case diet = "Diet"
    case reading = "Reading"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .exercise: return "figure.run"
        case .homework: return "pencil.and.list.clipboard"
        case .diet: return "fork.knife"
        case .reading: return "book.fill"
        case .other: return "star.fill"
        }
    }

    var colorHex: String {
        switch self {
        case .exercise: return "FF3B30"
        case .homework: return "007AFF"
        case .diet: return "34C759"
        case .reading: return "AF52DE"
        case .other: return "FF9500"
        }
    }
}

@Model
final class Goal {
    var name: String
    var icon: String
    var dailyTarget: Int
    var unit: String
    var colorHex: String
    var categoryRaw: String
    var createdAt: Date
    var isArchived: Bool

    @Relationship(deleteRule: .cascade, inverse: \GoalRecord.goal)
    var records: [GoalRecord]

    var category: GoalCategory {
        get { GoalCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    init(
        name: String,
        icon: String = "star.fill",
        dailyTarget: Int = 1,
        unit: String = "times",
        colorHex: String = "007AFF",
        category: GoalCategory = .other,
        createdAt: Date = .now,
        isArchived: Bool = false
    ) {
        self.name = name
        self.icon = icon
        self.dailyTarget = dailyTarget
        self.unit = unit
        self.colorHex = colorHex
        self.categoryRaw = category.rawValue
        self.createdAt = createdAt
        self.isArchived = isArchived
        self.records = []
    }

    var todayRecord: GoalRecord? {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        return records.first { Calendar.current.isDate($0.date, inSameDayAs: startOfDay) }
    }

    var todayCount: Int {
        todayRecord?.count ?? 0
    }

    var isCompletedToday: Bool {
        todayCount >= dailyTarget
    }

    var currentStreak: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        let completedDates = records
            .filter { $0.count >= dailyTarget }
            .map { calendar.startOfDay(for: $0.date) }
            .sorted(by: >)

        var seen = Set<Date>()
        let uniqueDates = completedDates.filter { seen.insert($0).inserted }

        guard let mostRecent = uniqueDates.first else { return 0 }

        let daysSinceLast = calendar.dateComponents([.day], from: mostRecent, to: today).day ?? 0
        guard daysSinceLast <= 1 else { return 0 }

        var streak = 1
        var previousDate = mostRecent

        for date in uniqueDates.dropFirst() {
            let gap = calendar.dateComponents([.day], from: date, to: previousDate).day ?? 0
            if gap == 1 {
                streak += 1
                previousDate = date
            } else {
                break
            }
        }

        return streak
    }
}
