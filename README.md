# AuraDash — WidgetKit Productivity Dashboard

AuraDash is a personal productivity iOS app built with SwiftUI that demonstrates **WidgetKit** home screen widgets. It provides a Focus Timer, Habit Tracker, and Daily Quote — each available as a fully interactive widget on the iOS Home Screen.

## Features

- **Focus Timer** — Pomodoro-style countdown with start/pause/reset controls and a live progress ring
- **Habit Tracker** — Daily habit management with streak counting and tap-to-complete rows
- **Daily Quote** — Rotating inspirational quotes drawn from a curated sample set
- **Widget Gallery** — In-app previews of all three widgets so users can see what they'll look like
- **App Groups** — Shared `UserDefaults` suite (`group.com.ryankaya.auradash`) so the widget extension always reads up-to-date data written by the main app

---

## WidgetKit Concepts Demonstrated

| Concept | Where Used |
|---|---|
| `TimelineProvider` | `FocusTimerProvider`, `HabitProvider`, `QuoteProvider` |
| `TimelineEntry` | `FocusTimerEntry`, `HabitEntry`, `QuoteEntry` |
| `Timeline` with `.after` policy | `HabitProvider` refreshes at midnight |
| `Timeline` with 30-second entries | `FocusTimerProvider` generates up to 60 countdown steps |
| `Timeline` with `.never` policy | Focus timer at rest — only reloaded by `WidgetCenter` |
| `WidgetBundle` | `AuraDashWidgetBundle` registers all three widgets |
| `StaticConfiguration` | All three widgets use static (non-intent) configuration |
| `.containerBackground(for: .widget)` | Each widget applies a `LinearGradient` background (iOS 17 API) |
| `@Environment(\.widgetFamily)` | `FocusTimerWidgetView` and `QuoteWidgetView` switch layout by size |
| `.supportedFamilies` | Focus/Quote: small + medium; Habit: medium + large |
| `WidgetCenter.shared.reloadTimelines(ofKind:)` | Called by `SharedDataService` after every save |
| `WidgetCenter.shared.reloadAllTimelines()` | Widget Gallery "Reload All" button |

---

## Architecture — MVVM

```
┌─────────────────────────────────────────────────────────────┐
│  Main App Target (AuraDash)                                 │
│                                                             │
│  Views  ──▶  ViewModels  ──▶  Services  ──▶  Models        │
│                                                             │
│  ContentView                DashboardViewModel              │
│  DashboardView  ◀──────────── HabitViewModel               │
│  HabitView                    FocusTimerViewModel           │
│  FocusTimerView                                             │
│  WidgetGalleryView         SharedDataService                │
│                              (UserDefaults App Group)       │
└──────────────────────────────┬──────────────────────────────┘
                               │  App Group shared store
                               │  group.com.ryankaya.auradash
┌──────────────────────────────▼──────────────────────────────┐
│  Widget Extension Target (AuraDashWidget)                   │
│                                                             │
│  AuraDashWidgetBundle                                       │
│    ├── FocusTimerWidget  (FocusTimerProvider + View)        │
│    ├── HabitWidget       (HabitProvider + View)             │
│    └── QuoteWidget       (QuoteProvider + View)             │
│                                                             │
│  WidgetSharedViews.swift  — inline copy of all shared types │
│   (Habit, FocusSession, DailyQuote, SharedDataService,      │
│    DateFormatter extension)                                 │
└─────────────────────────────────────────────────────────────┘
```

### Why are types duplicated?

The widget extension is a separate binary. Without a shared Swift Package or framework, each target needs its own copy of the types. `WidgetSharedViews.swift` contains the canonical copy for the widget target; the `AuraDash/Models/` and `AuraDash/Services/` files serve the main app target. Both compile identically — there is no runtime duplication.

---

## Project Structure

```
ios-widgetkit-auradash-20260408-161407-79188d/
  AuraDash.xcodeproj/
    project.pbxproj
  AuraDash/
    AuraDashApp.swift
    ContentView.swift
    Models/
      HabitModel.swift
      FocusSession.swift
      DailyQuote.swift
    ViewModels/
      HabitViewModel.swift
      FocusTimerViewModel.swift
      DashboardViewModel.swift
    Views/
      DashboardView.swift
      HabitView.swift
      FocusTimerView.swift
      WidgetGalleryView.swift
    Services/
      SharedDataService.swift
    Assets.xcassets/
    Info.plist
  AuraDashWidget/
    AuraDashWidgetBundle.swift
    FocusTimerWidget.swift
    HabitWidget.swift
    QuoteWidget.swift
    WidgetSharedViews.swift   ← shared types for widget target
    Assets.xcassets/
    Info.plist
```

---

## Requirements

- Xcode 15+
- iOS 17.0+ deployment target
- Swift 5.9

## Building

1. Open `AuraDash.xcodeproj` in Xcode
2. Select the **AuraDash** scheme
3. Choose an iOS 17 simulator or device
4. Build and run (`Cmd+R`)

To test widgets, run on a real device (or iOS 17 simulator) and add the widget from the Home Screen widget picker.

### App Group entitlement

For the widget to read data saved by the main app, both targets must share the App Group `group.com.ryankaya.auradash`. In Xcode:

1. Select the **AuraDash** target → Signing & Capabilities → `+` → App Groups → add `group.com.ryankaya.auradash`
2. Repeat for the **AuraDashWidget** target

Without the entitlement the code gracefully falls back to `UserDefaults.standard`, so the app still runs but the widget shows sample data.

---

## Apple Documentation

- [WidgetKit Overview](https://developer.apple.com/documentation/widgetkit)
- [Creating a Widget Extension](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension)

---

## License

MIT
