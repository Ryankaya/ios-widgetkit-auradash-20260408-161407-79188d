// Views/DashboardView.swift
import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var dashboardVM: DashboardViewModel
    @EnvironmentObject var habitVM: HabitViewModel
    @EnvironmentObject var focusVM: FocusTimerViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    greetingCard
                    habitSummaryCard
                    focusSummaryCard
                    quoteCard
                }
                .padding()
            }
            .navigationTitle("AuraDash")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var greetingCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(dashboardVM.greeting)
                    .font(.title2).bold()
                Text(Date(), style: .date)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "sparkles")
                .font(.largeTitle)
                .foregroundStyle(.indigo)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var habitSummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Habits Today", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundStyle(.green)

            HStack {
                VStack(alignment: .leading) {
                    Text("\(habitVM.completedTodayCount) / \(habitVM.habits.count)")
                        .font(.title).bold()
                    Text("completed")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                CircularProgressView(progress: habitVM.completionRate, color: .green)
                    .frame(width: 56, height: 56)
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var focusSummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Focus Timer", systemImage: "timer")
                .font(.headline)
                .foregroundStyle(.orange)

            HStack {
                VStack(alignment: .leading) {
                    Text(focusVM.displayTime)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                    Text(focusVM.session.state.rawValue.capitalized)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if focusVM.session.state == .idle || focusVM.session.state == .completed {
                    Button("Start") { focusVM.startSession() }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                } else {
                    Button("Pause") { focusVM.pauseSession() }
                        .buttonStyle(.bordered)
                        .tint(.orange)
                }
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var quoteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Daily Quote", systemImage: "quote.opening")
                .font(.headline)
                .foregroundStyle(.purple)
            Text("\"\(dashboardVM.todayQuote.text)\"")
                .font(.body)
                .italic()
            Text("— \(dashboardVM.todayQuote.author)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct CircularProgressView: View {
    let progress: Double
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 6)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)
        }
    }
}
