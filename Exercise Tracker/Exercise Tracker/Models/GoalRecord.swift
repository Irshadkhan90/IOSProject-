import Foundation
import SwiftData

@Model
final class GoalRecord {
    var date: Date
    var count: Int
    var goal: Goal?

    init(date: Date = .now, count: Int = 0, goal: Goal? = nil) {
        self.date = Calendar.current.startOfDay(for: date)
        self.count = count
        self.goal = goal
    }

    /// Increment count by a given amount.
    func increment(by amount: Int = 1) {
        count += amount
    }
}
