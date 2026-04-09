// ViewModels/DashboardViewModel.swift
import Foundation
import Combine

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var selectedTab: Int = 0
    let habitVM: HabitViewModel
    let focusVM: FocusTimerViewModel

    init() {
        self.habitVM = HabitViewModel()
        self.focusVM = FocusTimerViewModel()
    }

    var todayQuote: DailyQuote {
        DailyQuote.quoteForDate(Date())
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }
}
