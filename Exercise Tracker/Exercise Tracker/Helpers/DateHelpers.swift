import Foundation
import SwiftUI

extension Date {
    /// Returns the start of the calendar day for this date.
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    /// A short display string like "Mon, Jan 6".
    var shortDisplay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: self)
    }

    /// Returns an array of dates for the last N days (including today), newest first.
    static func lastNDays(_ n: Int) -> [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (0..<n).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
    }
}

extension Color {
    /// Initialize a SwiftUI Color from a hex string like "FF3B30".
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var hexNumber: UInt64 = 0
        scanner.scanHexInt64(&hexNumber)
        let r = Double((hexNumber & 0xFF0000) >> 16) / 255
        let g = Double((hexNumber & 0x00FF00) >> 8) / 255
        let b = Double(hexNumber & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
