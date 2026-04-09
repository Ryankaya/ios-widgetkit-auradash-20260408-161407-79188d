// AuraDashWidget/AuraDashWidgetBundle.swift
import WidgetKit
import SwiftUI

@main
struct AuraDashWidgetBundle: WidgetBundle {
    var body: some Widget {
        FocusTimerWidget()
        HabitWidget()
        QuoteWidget()
    }
}
