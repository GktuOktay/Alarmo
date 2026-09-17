import AppIntents

public struct AlarmoShortcuts: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: SetAlarmIntent(),
            phrases: [
                "Set alarm in \(.applicationName)",
                "Set morning alarm with \(.applicationName)",
                "Add \(.applicationName) alarm",
                "\(.applicationName)'da alarm kur",
                "\(.applicationName) ile alarm kur",
                "\(.applicationName) alarmı ekle"
            ],
            shortTitle: "Set Alarm",
            systemImageName: "alarm.fill"
        )

        AppShortcut(
            intent: ListAlarmsIntent(),
            phrases: [
                "Show my \(.applicationName) alarms",
                "\(.applicationName) alarmlarımı göster"
            ],
            shortTitle: "List Alarms",
            systemImageName: "list.bullet"
        )
    }
}
