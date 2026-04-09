// AuraDashWidget/QuoteWidget.swift
import WidgetKit
import SwiftUI

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: DailyQuote
}

struct QuoteProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(date: Date(), quote: DailyQuote.samples[0])
    }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        completion(QuoteEntry(date: Date(), quote: DailyQuote.quoteForDate(Date())))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        var entries: [QuoteEntry] = []
        // Update every hour with same daily quote
        let currentDate = Date()
        for hourOffset in 0..<24 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            entries.append(QuoteEntry(date: entryDate, quote: DailyQuote.quoteForDate(entryDate)))
        }
        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
}

struct QuoteWidget: Widget {
    let kind: String = "QuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [Color.purple.opacity(0.8), Color.indigo.opacity(0.7)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                }
        }
        .configurationDisplayName("Daily Quote")
        .description("An inspiring quote to keep you motivated throughout the day.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct QuoteWidgetView: View {
    let entry: QuoteEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "quote.opening")
                .foregroundStyle(.white.opacity(0.6))
                .font(family == .systemSmall ? .body : .title2)
            Spacer()
            Text(entry.quote.text)
                .font(family == .systemSmall ? .caption : .subheadline)
                .italic()
                .foregroundStyle(.white)
                .lineLimit(family == .systemSmall ? 3 : 4)
                .minimumScaleFactor(0.8)
            Text("— \(entry.quote.author)")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
    }
}
