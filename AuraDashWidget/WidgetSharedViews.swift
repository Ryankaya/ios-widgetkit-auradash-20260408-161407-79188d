// AuraDashWidget/WidgetSharedViews.swift
// Shared model and service types compiled into the widget extension target.
// In production, these would live in a shared Swift Package.
import SwiftUI
import WidgetKit
import Foundation

// MARK: - DateFormatter

extension DateFormatter {
    static let isoDate: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}

// MARK: - Habit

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

// MARK: - FocusSession

enum FocusState: String, Codable {
    case idle, running, paused, completed
}

struct FocusSession: Codable {
    var durationMinutes: Int
    var startDate: Date?
    var endDate: Date?
    var state: FocusState

    var remainingSeconds: TimeInterval {
        guard state == .running, let start = startDate else {
            return TimeInterval(durationMinutes * 60)
        }
        let elapsed = Date().timeIntervalSince(start)
        return max(0, TimeInterval(durationMinutes * 60) - elapsed)
    }

    var progressFraction: Double {
        let total = TimeInterval(durationMinutes * 60)
        return 1.0 - (remainingSeconds / total)
    }

    static let `default` = FocusSession(durationMinutes: 25, startDate: nil, endDate: nil, state: .idle)
}

// MARK: - DailyQuote

struct DailyQuote: Codable {
    let text: String
    let author: String
    let date: String  // yyyy-MM-dd

    static let samples: [DailyQuote] = [
        DailyQuote(text: "The secret of getting ahead is getting started.", author: "Mark Twain", date: ""),
        DailyQuote(text: "It always seems impossible until it's done.", author: "Nelson Mandela", date: ""),
        DailyQuote(text: "Don't watch the clock; do what it does. Keep going.", author: "Sam Levenson", date: ""),
        DailyQuote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs", date: ""),
        DailyQuote(text: "Believe you can and you're halfway there.", author: "Theodore Roosevelt", date: ""),
        DailyQuote(text: "Act as if what you do makes a difference. It does.", author: "William James", date: ""),
        DailyQuote(text: "Success is not final, failure is not fatal: it is the courage to continue that counts.", author: "Winston Churchill", date: ""),
    ]

    static func quoteForDate(_ date: Date) -> DailyQuote {
        let calendar = Calendar.current
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let idx = (day - 1) % samples.count
        let q = samples[idx]
        return DailyQuote(text: q.text, author: q.author, date: DateFormatter.isoDate.string(from: date))
    }
}

// MARK: - SharedDataService

final class SharedDataService {
    static let shared = SharedDataService()
    private let suiteName = "group.com.ryankaya.auradash"

    private var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? UserDefaults.standard
    }

    private enum Keys {
        static let habits = "habits"
        static let focusSession = "focusSession"
    }

    func saveHabits(_ habits: [Habit]) {
        if let data = try? JSONEncoder().encode(habits) {
            defaults.set(data, forKey: Keys.habits)
            WidgetCenter.shared.reloadTimelines(ofKind: "HabitWidget")
        }
    }

    func loadHabits() -> [Habit] {
        guard let data = defaults.data(forKey: Keys.habits),
              let habits = try? JSONDecoder().decode([Habit].self, from: data) else {
            return Self.sampleHabits
        }
        return habits
    }

    func saveFocusSession(_ session: FocusSession) {
        if let data = try? JSONEncoder().encode(session) {
            defaults.set(data, forKey: Keys.focusSession)
            WidgetCenter.shared.reloadTimelines(ofKind: "FocusTimerWidget")
        }
    }

    func loadFocusSession() -> FocusSession {
        guard let data = defaults.data(forKey: Keys.focusSession),
              let session = try? JSONDecoder().decode(FocusSession.self, from: data) else {
            return .default
        }
        return session
    }

    private static let sampleHabits: [Habit] = [
        Habit(id: UUID(), name: "Morning Run", emoji: "🏃", completedDates: [], streakCount: 0),
        Habit(id: UUID(), name: "Read 20 Pages", emoji: "📚", completedDates: [], streakCount: 0),
        Habit(id: UUID(), name: "Meditate", emoji: "🧘", completedDates: [], streakCount: 0),
        Habit(id: UUID(), name: "Drink 8 Glasses", emoji: "💧", completedDates: [], streakCount: 0),
    ]
}
