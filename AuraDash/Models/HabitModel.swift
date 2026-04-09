// Models/HabitModel.swift
import Foundation

struct Habit: Identifiable, Codable {
    let id: UUID
    var name: String
    var emoji: String
    var completedDates: [String]  // ISO date strings "yyyy-MM-dd"
    var streakCount: Int

    var isCompletedToday: Bool {
        let today = DateFormatter.isoDate.string(from: Date())
        return completedDates.contains(today)
    }

    mutating func toggleToday() {
        let today = DateFormatter.isoDate.string(from: Date())
        if let idx = completedDates.firstIndex(of: today) {
            completedDates.remove(at: idx)
            streakCount = max(0, streakCount - 1)
        } else {
            completedDates.append(today)
            streakCount += 1
        }
    }
}

extension DateFormatter {
    static let isoDate: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
