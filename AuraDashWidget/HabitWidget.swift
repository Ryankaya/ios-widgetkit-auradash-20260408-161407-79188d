// AuraDashWidget/HabitWidget.swift
import WidgetKit
import SwiftUI

struct HabitEntry: TimelineEntry {
    let date: Date
    let habits: [Habit]
    let completedCount: Int
    let totalCount: Int
}

struct HabitProvider: TimelineProvider {
    func placeholder(in context: Context) -> HabitEntry {
        HabitEntry(date: Date(), habits: [], completedCount: 2, totalCount: 4)
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitEntry>) -> Void) {
        let entry = makeEntry()
        // Refresh at midnight to reset daily state
        let midnight = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: Date())!)
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }

    private func makeEntry() -> HabitEntry {
        let habits = SharedDataService.shared.loadHabits()
        let completed = habits.filter { $0.isCompletedToday }.count
        return HabitEntry(date: Date(), habits: habits, completedCount: completed, totalCount: habits.count)
    }
}

struct HabitWidget: Widget {
    let kind: String = "HabitWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HabitProvider()) { entry in
            HabitWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [Color.green.opacity(0.75), Color.teal.opacity(0.65)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                }
        }
        .configurationDisplayName("Daily Habits")
        .description("See your habit progress right on the home screen.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct HabitWidgetView: View {
    let entry: HabitEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Habits", systemImage: "checkmark.seal.fill")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text("\(entry.completedCount)/\(entry.totalCount)")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
            }

            let habitsToShow = family == .systemLarge ? entry.habits : Array(entry.habits.prefix(4))
            ForEach(habitsToShow) { habit in
                HStack(spacing: 8) {
                    Text(habit.emoji).font(.body)
                    Text(habit.name)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(habit.isCompletedToday ? .white : .white.opacity(0.5))
                }
            }
            Spacer()
        }
        .padding()
    }
}
