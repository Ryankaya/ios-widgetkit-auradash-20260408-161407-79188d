// Services/SharedDataService.swift
import Foundation
import WidgetKit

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
