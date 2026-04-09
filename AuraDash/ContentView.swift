// ContentView.swift
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var dashboardVM: DashboardViewModel

    var body: some View {
        TabView(selection: $dashboardVM.selectedTab) {
            DashboardView()
                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2") }
                .tag(0)
            HabitView()
                .tabItem { Label("Habits", systemImage: "checkmark.seal") }
                .tag(1)
            FocusTimerView()
                .tabItem { Label("Focus", systemImage: "timer") }
                .tag(2)
            WidgetGalleryView()
                .tabItem { Label("Widgets", systemImage: "rectangle.3.group") }
                .tag(3)
        }
        .accentColor(.indigo)
    }
}
