import Foundation
import AlarmoCore

/// Picks the best available alarm backend at runtime: AlarmKit on iOS 26+ gives a native
/// full-screen alert that shows even over the lock screen; older iOS falls back to the
/// existing local-notification + in-app ringing screen approach.
public struct HybridAlarmScheduler: NotificationScheduling {
    public init() {}

    public func prepareCategories() async {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *) {
            await AlarmKitScheduler().prepareCategories()
        } else {
            await LocalNotificationScheduler().prepareCategories()
        }
        #else
        await LocalNotificationScheduler().prepareCategories()
        #endif
    }

    public func requestAuthorization() async throws -> Bool {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *) {
            return try await AlarmKitScheduler().requestAuthorization()
        } else {
            return try await LocalNotificationScheduler().requestAuthorization()
        }
        #else
        return try await LocalNotificationScheduler().requestAuthorization()
        #endif
    }

    public func schedule(
        instanceId: UUID,
        alarmId: UUID,
        fireDate: Date,
        title: String,
        body: String,
        soundId: String,
        soundVolume: Double
    ) async throws {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *) {
            try await AlarmKitScheduler().schedule(
                instanceId: instanceId,
                alarmId: alarmId,
                fireDate: fireDate,
                title: title,
                body: body,
                soundId: soundId,
                soundVolume: soundVolume
            )
        } else {
            try await LocalNotificationScheduler().schedule(
                instanceId: instanceId,
                alarmId: alarmId,
                fireDate: fireDate,
                title: title,
                body: body,
                soundId: soundId,
                soundVolume: soundVolume
            )
        }
        #else
        try await LocalNotificationScheduler().schedule(
            instanceId: instanceId,
            alarmId: alarmId,
            fireDate: fireDate,
            title: title,
            body: body,
            soundId: soundId,
            soundVolume: soundVolume
        )
        #endif
    }

    /// Always a plain local notification, regardless of OS version — AlarmKit has no
    /// quiet/informational mode, so quiet reminders never go through it.
    public func scheduleQuietReminder(
        instanceId: UUID,
        alarmId: UUID,
        fireDate: Date,
        title: String,
        body: String
    ) async throws {
        try await LocalNotificationScheduler().scheduleQuietReminder(
            instanceId: instanceId,
            alarmId: alarmId,
            fireDate: fireDate,
            title: title,
            body: body
        )
    }

    public func cancelPending(instanceIds: [UUID]) async {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *) {
            await AlarmKitScheduler().cancelPending(instanceIds: instanceIds)
        } else {
            await LocalNotificationScheduler().cancelPending(instanceIds: instanceIds)
        }
        #else
        await LocalNotificationScheduler().cancelPending(instanceIds: instanceIds)
        #endif
    }
}
