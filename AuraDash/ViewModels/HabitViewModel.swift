// ViewModels/HabitViewModel.swift
import Foundation
import Combine

@MainActor
final class HabitViewModel: ObservableObject {
    @Published private(set) var habits: [Habit] = []
    private let service = SharedDataService.shared

    init() {
        habits = service.loadHabits()
    }

    func toggleHabit(_ habit: Habit) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[idx].toggleToday()
        service.saveHabits(habits)
    }

    func addHabit(name: String, emoji: String) {
        let habit = Habit(id: UUID(), name: name, emoji: emoji, completedDates: [], streakCount: 0)
        habits.append(habit)
        service.saveHabits(habits)
    }

    func deleteHabit(at offsets: IndexSet) {
        habits.remove(atOffsets: offsets)
        service.saveHabits(habits)
    }

    var completedTodayCount: Int {
        habits.filter { $0.isCompletedToday }.count
    }

    var completionRate: Double {
        guard !habits.isEmpty else { return 0 }
        return Double(completedTodayCount) / Double(habits.count)
    }
}
