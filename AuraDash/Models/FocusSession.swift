// Models/FocusSession.swift
import Foundation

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
