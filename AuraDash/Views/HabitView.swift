// Views/HabitView.swift
import SwiftUI

struct HabitView: View {
    @EnvironmentObject var habitVM: HabitViewModel
    @State private var showAddHabit = false
    @State private var newName = ""
    @State private var newEmoji = "⭐"

    var body: some View {
        NavigationStack {
            List {
                ForEach(habitVM.habits) { habit in
                    HabitRowView(habit: habit) {
                        habitVM.toggleHabit(habit)
                    }
                }
                .onDelete(perform: habitVM.deleteHabit)
            }
            .navigationTitle("Habits")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showAddHabit = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddHabit) {
                addHabitSheet
            }
        }
    }

    private var addHabitSheet: some View {
        NavigationStack {
            Form {
                Section("New Habit") {
                    TextField("Habit name", text: $newName)
                    TextField("Emoji", text: $newEmoji)
                }
            }
            .navigationTitle("Add Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showAddHabit = false
                        newName = ""
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !newName.isEmpty else { return }
                        habitVM.addHabit(name: newName, emoji: newEmoji)
                        showAddHabit = false
                        newName = ""
                        newEmoji = "⭐"
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct HabitRowView: View {
    let habit: Habit
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(habit.emoji)
                .font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.body)
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                        .font(.caption)
                    Text("\(habit.streakCount) day streak")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button(action: onToggle) {
                Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(habit.isCompletedToday ? .green : .secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}
