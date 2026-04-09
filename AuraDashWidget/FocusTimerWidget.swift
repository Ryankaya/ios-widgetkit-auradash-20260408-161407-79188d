// AuraDashWidget/FocusTimerWidget.swift
import WidgetKit
import SwiftUI

struct FocusTimerEntry: TimelineEntry {
    let date: Date
    let displayTime: String
    let state: FocusState
    let progress: Double
}

struct FocusTimerProvider: TimelineProvider {
    func placeholder(in context: Context) -> FocusTimerEntry {
        FocusTimerEntry(date: Date(), displayTime: "25:00", state: .idle, progress: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (FocusTimerEntry) -> Void) {
        let entry = makeEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FocusTimerEntry>) -> Void) {
        let session = SharedDataService.shared.loadFocusSession()
        var entries: [FocusTimerEntry] = []

        if session.state == .running, let endDate = session.endDate {
            // Generate entries every 30 seconds until the session ends
            var current = Date()
            while current < endDate && entries.count < 60 {
                let elapsed = current.timeIntervalSince(session.startDate ?? current)
                let remaining = max(0, TimeInterval(session.durationMinutes * 60) - elapsed)
                let secs = Int(remaining)
                let displayTime = String(format: "%02d:%02d", secs / 60, secs % 60)
                let progress = 1.0 - (remaining / TimeInterval(session.durationMinutes * 60))
                entries.append(FocusTimerEntry(date: current, displayTime: displayTime, state: .running, progress: progress))
                current = current.addingTimeInterval(30)
            }
            let doneEntry = FocusTimerEntry(date: endDate, displayTime: "00:00", state: .completed, progress: 1.0)
            entries.append(doneEntry)
            let timeline = Timeline(entries: entries, policy: .atEnd)
            completion(timeline)
        } else {
            let entry = makeEntry()
            let timeline = Timeline(entries: [entry], policy: .never)
            completion(timeline)
        }
    }

    private func makeEntry() -> FocusTimerEntry {
        let session = SharedDataService.shared.loadFocusSession()
        let remaining = session.remainingSeconds
        let secs = Int(remaining)
        let displayTime = String(format: "%02d:%02d", secs / 60, secs % 60)
        return FocusTimerEntry(date: Date(), displayTime: displayTime, state: session.state, progress: session.progressFraction)
    }
}

struct FocusTimerWidget: Widget {
    let kind: String = "FocusTimerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FocusTimerProvider()) { entry in
            FocusTimerWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [Color.orange.opacity(0.85), Color.red.opacity(0.7)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                }
        }
        .configurationDisplayName("Focus Timer")
        .description("Track your Pomodoro focus sessions from the home screen.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct FocusTimerWidgetView: View {
    let entry: FocusTimerEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        default:
            mediumView
        }
    }

    private var smallView: some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: "timer")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
                Text("Focus")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
            }
            Spacer()
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.3), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(entry.displayTime)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 80, height: 80)
            Spacer()
            Text(entry.state.rawValue.capitalized)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
    }

    private var mediumView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Label("Focus Timer", systemImage: "timer")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text(entry.displayTime)
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(entry.state.rawValue.capitalized)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.3), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 80, height: 80)
        }
        .padding()
    }
}
