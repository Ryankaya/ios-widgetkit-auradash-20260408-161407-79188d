// Views/WidgetGalleryView.swift
import SwiftUI
import WidgetKit

struct WidgetGalleryView: View {
    @EnvironmentObject var habitVM: HabitViewModel
    @EnvironmentObject var focusVM: FocusTimerViewModel
    @EnvironmentObject var dashboardVM: DashboardViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    sectionHeader("Focus Timer Widget")
                    FocusWidgetPreview(session: focusVM.session, displayTime: focusVM.displayTime)
                        .frame(height: 155)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.1), radius: 8)

                    sectionHeader("Habit Widget")
                    HabitWidgetPreview(habits: Array(habitVM.habits.prefix(4)))
                        .frame(height: 155)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.1), radius: 8)

                    sectionHeader("Quote Widget")
                    QuoteWidgetPreview(quote: dashboardVM.todayQuote)
                        .frame(height: 155)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.1), radius: 8)

                    reloadButton
                }
                .padding()
            }
            .navigationTitle("Widget Gallery")
            .background(Color(.systemGroupedBackground))
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
        }
    }

    private var reloadButton: some View {
        Button {
            WidgetCenter.shared.reloadAllTimelines()
        } label: {
            Label("Reload All Widgets", systemImage: "arrow.clockwise")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(.indigo)
    }
}

// In-app previews that mirror the widget appearance
struct FocusWidgetPreview: View {
    let session: FocusSession
    let displayTime: String

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.orange.opacity(0.8), Color.red.opacity(0.7)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "timer").font(.caption).foregroundStyle(.white.opacity(0.8))
                    Text("Focus").font(.caption).foregroundStyle(.white.opacity(0.8))
                    Spacer()
                }
                Spacer()
                Text(displayTime)
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(session.state.rawValue.capitalized)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
            }
            .padding()
        }
    }
}

struct HabitWidgetPreview: View {
    let habits: [Habit]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.green.opacity(0.7), Color.teal.opacity(0.6)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "checkmark.seal.fill").font(.caption).foregroundStyle(.white.opacity(0.8))
                    Text("Habits").font(.caption).foregroundStyle(.white.opacity(0.8))
                    Spacer()
                }
                ForEach(habits) { habit in
                    HStack(spacing: 6) {
                        Text(habit.emoji).font(.caption)
                        Text(habit.name)
                            .font(.caption)
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundStyle(.white)
                    }
                }
                Spacer()
            }
            .padding()
        }
    }
}

struct QuoteWidgetPreview: View {
    let quote: DailyQuote

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.purple.opacity(0.8), Color.indigo.opacity(0.7)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "quote.opening")
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Text(quote.text)
                    .font(.caption)
                    .italic()
                    .foregroundStyle(.white)
                    .lineLimit(3)
                Text("— \(quote.author)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding()
        }
    }
}
