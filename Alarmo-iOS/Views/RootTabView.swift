import SwiftUI
import SwiftData
import AlarmoCore
enum AppTab: Hashable {
    case calendar
    case alarms
    case groups
    case settings
}

struct RootTabView: View {
    @Bindable var preferences: AppPreferences
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: AppTab = .calendar
    @State private var widgetToast: String?

    var body: some View {
        if !preferences.hasCompletedOnboarding {
            OnboardingContainerView(onFinished: {
                preferences.hasCompletedOnboarding = true
            })
            .environment(\.locale, preferences.locale)
            .preferredColorScheme(preferences.appearance.preferredColorScheme)
        } else {
            mainTabView
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            CalendarView()
                .environment(preferences)
                .tabItem { Label("tab.calendar", systemImage: "calendar") }
                .tag(AppTab.calendar)

            AlarmListView()
                .tabItem { Label("tab.alarms", systemImage: "alarm") }
                .tag(AppTab.alarms)

            GroupListView()
                .tabItem { Label("tab.groups", systemImage: "rectangle.3.group") }
                .tag(AppTab.groups)

            SettingsView(preferences: preferences)
                .tabItem { Label("tab.settings", systemImage: "gearshape") }
                .tag(AppTab.settings)
        }
        .environment(\.locale, preferences.locale)
        .preferredColorScheme(preferences.appearance.preferredColorScheme)
        .toast($widgetToast, duration: 3)
        .onChange(of: selectedTab) { _, tab in
            switch tab {
            case .calendar:  AnalyticsService.logScreen("Calendar", class: "CalendarView")
            case .alarms:    AnalyticsService.logScreen("Alarms", class: "AlarmListView")
            case .groups:    AnalyticsService.logScreen("Groups", class: "GroupListView")
            case .settings:  AnalyticsService.logScreen("Settings", class: "SettingsView")
            }
        }
        .onOpenURL { url in
            handle(url)
        }
    }

    private func handle(_ url: URL) {
        guard let link = WidgetDeepLink(url: url) else { return }
        switch link {
        case .openAlarms:
            selectedTab = .alarms
        case .confirmWake(let groupId):
            Task { await confirmWake(groupId: groupId) }
        }
    }

    /// The widget can't do this itself — cancelling means touching SwiftData and
    /// withdrawing the app's pending notification requests, neither of which is
    /// reachable from an extension process. The widget states the intent, the
    /// app carries it out.
    private func confirmWake(groupId: UUID) async {
        do {
            try await AlarmActions(container: modelContext.container)
                .cancel(scope: .groupToday(groupId), reason: .wakeWidget)
            widgetToast = String(localized: "widget.confirmed_toast")
        } catch {
            widgetToast = String(localized: "error.stop_today")
        }
    }
}

#Preview {
    RootTabView(preferences: AppPreferences())
        .modelContainer(ModelContainerFactory.makePreview())
}
