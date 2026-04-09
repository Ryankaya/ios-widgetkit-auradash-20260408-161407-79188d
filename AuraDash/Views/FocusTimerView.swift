// Views/FocusTimerView.swift
import SwiftUI

struct FocusTimerView: View {
    @EnvironmentObject var focusVM: FocusTimerViewModel

    private let durationOptions = [15, 20, 25, 30, 45, 60]

    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                timerRing
                controls
                durationPicker
            }
            .padding()
            .navigationTitle("Focus Timer")
        }
    }

    private var timerRing: some View {
        ZStack {
            Circle()
                .stroke(Color.orange.opacity(0.15), lineWidth: 18)
                .frame(width: 220, height: 220)

            Circle()
                .trim(from: 0, to: focusVM.session.progressFraction)
                .stroke(
                    LinearGradient(colors: [.orange, .red],
                                   startPoint: .topLeading,
                                   endPoint: .bottomTrailing),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 220, height: 220)
                .animation(.easeInOut(duration: 1), value: focusVM.session.progressFraction)

            VStack(spacing: 4) {
                Text(focusVM.displayTime)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                Text(focusVM.session.state.rawValue.capitalized)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var controls: some View {
        HStack(spacing: 24) {
            Button(action: focusVM.resetSession) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title2)
                    .frame(width: 56, height: 56)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .buttonStyle(.plain)

            Button(action: {
                if focusVM.session.state == .running {
                    focusVM.pauseSession()
                } else {
                    focusVM.startSession()
                }
            }) {
                Image(systemName: focusVM.session.state == .running ? "pause.fill" : "play.fill")
                    .font(.title)
                    .frame(width: 72, height: 72)
                    .background(.orange, in: Circle())
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            Circle()
                .fill(Color.clear)
                .frame(width: 56, height: 56)
        }
    }

    private var durationPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Duration")
                .font(.headline)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(durationOptions, id: \.self) { mins in
                        Button("\(mins)m") {
                            focusVM.setDuration(mins)
                        }
                        .buttonStyle(.bordered)
                        .tint(focusVM.session.durationMinutes == mins ? .orange : .secondary)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
