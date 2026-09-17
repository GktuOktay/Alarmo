import FirebaseAnalytics

/// Uygulama genelinde Analytics etkinliklerini tek noktadan gönderir.
/// Tüm etkinlik adları ve parametre isimleri burada tanımlıdır; çağıran
/// katmanlar ham string kullanmaz.
enum AnalyticsService {

    // MARK: - Alarm etkinlikleri

    static func logAlarmCreated(soundId: String) {
        Analytics.logEvent("alarm_created", parameters: ["sound_id": soundId])
    }

    static func logAlarmDismissed(groupId: String?) {
        Analytics.logEvent("alarm_dismissed", parameters: ["has_group": groupId != nil])
    }

    static func logAlarmSnoozed() {
        Analytics.logEvent("alarm_snoozed", parameters: nil)
    }

    static func logAlarmStoppedToday() {
        Analytics.logEvent("alarm_stopped_today", parameters: nil)
    }

    // MARK: - Ses etkinlikleri

    static func logSoundPreviewed(soundId: String) {
        Analytics.logEvent("sound_previewed", parameters: ["sound_id": soundId])
    }

    static func logSoundDownloaded(soundId: String) {
        Analytics.logEvent("sound_downloaded", parameters: ["sound_id": soundId])
    }

    // MARK: - Ekran görüntüleme

    static func logScreen(_ name: String, class screenClass: String) {
        Analytics.logEvent(AnalyticsEventScreenView, parameters: [
            AnalyticsParameterScreenName: name,
            AnalyticsParameterScreenClass: screenClass
        ])
    }
}
