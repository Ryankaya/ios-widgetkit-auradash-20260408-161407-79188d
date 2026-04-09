// ViewModels/FocusTimerViewModel.swift
import Foundation
import Combine
import WidgetKit

@MainActor
final class FocusTimerViewModel: ObservableObject {
    @Published private(set) var session: FocusSession
    @Published private(set) var displayTime: String = "25:00"

    private var timer: AnyCancellable?
    private let service = SharedDataService.shared

    init() {
        self.session = service.loadFocusSession()
        updateDisplay()
    }

    func startSession() {
        session.state = .running
        session.startDate = Date()
        session.endDate = Date().addingTimeInterval(TimeInterval(session.durationMinutes * 60))
        service.saveFocusSession(session)
        startTick()
    }

    func pauseSession() {
        session.state = .paused
        timer?.cancel()
        service.saveFocusSession(session)
    }

    func resetSession() {
        timer?.cancel()
        session = FocusSession(durationMinutes: session.durationMinutes, startDate: nil, endDate: nil, state: .idle)
        service.saveFocusSession(session)
        updateDisplay()
    }

    func setDuration(_ minutes: Int) {
        guard session.state == .idle else { return }
        session = FocusSession(durationMinutes: minutes, startDate: nil, endDate: nil, state: .idle)
        updateDisplay()
    }

    private func startTick() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.updateDisplay()
                if self.session.remainingSeconds <= 0 {
                    self.session.state = .completed
                    self.timer?.cancel()
                    self.service.saveFocusSession(self.session)
                }
            }
    }

    private func updateDisplay() {
        let secs = Int(session.remainingSeconds)
        displayTime = String(format: "%02d:%02d", secs / 60, secs % 60)
    }
}
