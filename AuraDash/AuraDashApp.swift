// AuraDashApp.swift
import SwiftUI

@main
struct AuraDashApp: App {
    @StateObject private var dashboardVM = DashboardViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dashboardVM)
                .environmentObject(dashboardVM.habitVM)
                .environmentObject(dashboardVM.focusVM)
        }
    }
}
