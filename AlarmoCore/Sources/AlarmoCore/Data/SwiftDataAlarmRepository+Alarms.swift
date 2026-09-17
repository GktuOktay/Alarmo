import Foundation
import SwiftData

/// Alarm ve grup yaşam döngüsü: oluşturma, düzenleme, gruba atama, haftalık program.
extension SwiftDataAlarmRepository {
    public func createAlarm(from prepared: PreparedAlarm) async throws -> CreateAlarmResult {
        let group: AlarmGroup?
        if let groupId = prepared.groupId {
            group = try requireGroup(id: groupId)
        } else {
            group = nil
        }

        let alarm = Alarm(
            id: prepared.id,
            title: prepared.title,
            time: prepared.time,
            daysOfWeek: prepared.daysOfWeek,
            soundId: prepared.soundId,
            soundVolume: prepared.soundVolume,
            snoozeEnabled: prepared.snoozeEnabled,
            snoozeMinutes: prepared.snoozeMinutes,
            isWakeSchedule: prepared.isWakeSchedule,
            endsOn: prepared.endsOn,
            group: group,
            createdAt: prepared.createdAt,
            updatedAt: prepared.updatedAt
        )
        modelContext.insert(alarm)

        let calendar = Calendar.autoupdatingCurrent
        var schedules: [AlarmSchedule] = []
        for spec in prepared.instances {
            let instance = AlarmInstance(
                scheduledDate: spec.scheduledDate,
                scheduledTime: spec.scheduledTime,
                status: .pending,
                updatedAt: prepared.updatedAt
            )
            instance.alarm = alarm
            modelContext.insert(instance)
            if let fire = AlarmFireDate.make(day: spec.scheduledDate, time: spec.scheduledTime, calendar: calendar) {
                schedules.append(AlarmSchedule(
                    instanceId: instance.id,
                    alarmId: alarm.id,
                    fireDate: fire,
                    soundId: alarm.soundId,
                    soundVolume: alarm.soundVolume,
                    isReminderEnabled: alarm.isReminderEnabled
                ))
            }
        }

        try modelContext.save()

        // Near-term materialization for notifications only — pattern stays the source of truth.
        let upcoming = try materializeUpcoming(
            for: [alarm],
            horizonDays: AlarmHorizon.notificationDays,
            calendar: calendar,
            now: Date()
        )
        schedules.append(contentsOf: upcoming)

        return CreateAlarmResult(
            alarmId: alarm.id,
            groupId: group?.id,
            instanceCount: schedules.count,
            schedules: schedules,
            title: alarm.title
        )
    }

    public func createGroup(name: String) async throws -> UUID {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw SwiftDataAlarmRepositoryError.groupNotFound }
        let group = AlarmGroup(name: trimmed)
        modelContext.insert(group)
        try modelContext.save()
        return group.id
    }

    /// Updates the core editable fields of an existing alarm (used by the edit screen) and
    /// re-materializes upcoming pending instances to match the new pattern. Historical
    /// (already fired/dismissed/snoozed) instances are left untouched.
    public func updateAlarmPattern(
        alarmId: UUID,
        title: String,
        time: ClockTime,
        daysOfWeek: [Weekday],
        endsOn: Date?,
        soundId: String,
        soundVolume: Double,
        groupId: UUID?
    ) async throws -> CreateAlarmResult {
        let alarm = try requireAlarm(id: alarmId)
        let group: AlarmGroup?
        if let groupId {
            group = try requireGroup(id: groupId)
        } else {
            group = nil
        }

        let now = Date()
        // `.fired` instances are alarms that rang but were never dismissed/snoozed (e.g. user
        // didn't interact). When the pattern changes they are stale and must be cleared so the
        // re-materialized schedule takes over correctly.
        let staleInstances = (alarm.instances ?? []).filter { $0.status == .pending || $0.status == .fired }
        let staleInstanceIds = staleInstances.map(\.id)
        for instance in staleInstances {
            modelContext.delete(instance)
        }

        alarm.title = title
        alarm.time = time
        alarm.daysOfWeek = daysOfWeek
        alarm.endsOn = endsOn
        alarm.soundId = soundId
        alarm.soundVolume = AlarmSoundCatalog.clampVolume(soundVolume)
        alarm.group = group
        alarm.updatedAt = now
        try modelContext.save()

        let calendar = Calendar.autoupdatingCurrent
        let schedules = try materializeUpcoming(
            for: [alarm],
            horizonDays: AlarmHorizon.notificationDays,
            calendar: calendar,
            now: now
        )

        return CreateAlarmResult(
            alarmId: alarm.id,
            groupId: group?.id,
            instanceCount: schedules.count,
            schedules: schedules,
            title: alarm.title,
            cancelledInstanceIds: staleInstanceIds
        )
    }

    public func setAlarmActive(alarmId: UUID, isActive: Bool) async throws {
        let alarm = try requireAlarm(id: alarmId)
        alarm.isActive = isActive
        alarm.updatedAt = Date()
        try modelContext.save()
    }

    public func assignAlarm(alarmId: UUID, to groupId: UUID?) async throws {
        let alarm = try requireAlarm(id: alarmId)
        if let groupId {
            alarm.group = try requireGroup(id: groupId)
        } else {
            alarm.group = nil
        }
        alarm.updatedAt = Date()
        try modelContext.save()
    }

    public func setWakeScheduleAlarm(alarmId: UUID?) async throws {
        let alarms = try modelContext.fetch(FetchDescriptor<Alarm>())
        let currentWakeId = alarms.first(where: \.isWakeSchedule)?.id
        let stamp = Date()

        if let alarmId {
            _ = try requireAlarm(id: alarmId)
            let selected = WakeSchedulePolicy.applying(selectedId: alarmId, currentWakeId: currentWakeId)
            for alarm in alarms {
                let shouldWake = alarm.id == selected
                if alarm.isWakeSchedule != shouldWake {
                    alarm.isWakeSchedule = shouldWake
                    alarm.updatedAt = stamp
                }
            }
        } else {
            for alarm in alarms where alarm.isWakeSchedule {
                alarm.isWakeSchedule = false
                alarm.updatedAt = stamp
            }
        }
        try modelContext.save()
    }

    /// Reads the current 7-day (Monday…Sunday) sleep/wake schedule table, built from
    /// whichever `Alarm` rows are tagged as weekly-schedule entries.
    public func fetchWeeklySchedule() async throws -> [WeeklyScheduleEntry] {
        let alarms = try modelContext.fetch(FetchDescriptor<Alarm>())
        let snapshots: [WeeklyScheduleAlarmSnapshot] = alarms.compactMap { alarm in
            guard let day = alarm.weeklyScheduleDay, let kind = alarm.weeklyScheduleKind else { return nil }
            return WeeklyScheduleAlarmSnapshot(
                day: day,
                kind: kind,
                time: alarm.time,
                isReminderEnabled: alarm.isReminderEnabled
            )
        }
        return WeeklySleepSchedule.build(from: snapshots)
    }

    /// Creates or updates the single `Alarm` row backing one (day, kind) cell of the
    /// weekly sleep/wake schedule table, and re-materializes its upcoming notification
    /// schedules — mirrors `updateAlarmPattern`'s re-materialize-on-change pattern.
    @discardableResult
    public func upsertWeeklyScheduleEntry(
        day: Weekday,
        kind: WeeklyScheduleKind,
        time: ClockTime,
        isReminderEnabled: Bool,
        title: String
    ) async throws -> [AlarmSchedule] {
        let alarms = try modelContext.fetch(FetchDescriptor<Alarm>())
        let now = Date()
        let alarm: Alarm

        if let existing = alarms.first(where: { $0.weeklyScheduleDay == day && $0.weeklyScheduleKind == kind }) {
            alarm = existing
            let staleInstances = (alarm.instances ?? []).filter { $0.status == .pending || $0.status == .fired }
            for instance in staleInstances {
                modelContext.delete(instance)
            }
            alarm.time = time
            alarm.isReminderEnabled = isReminderEnabled
            alarm.updatedAt = now
        } else {
            alarm = Alarm(
                title: title,
                time: time,
                daysOfWeek: [day],
                snoozeEnabled: kind == .wake,
                createdAt: now,
                updatedAt: now,
                weeklyScheduleDay: day,
                weeklyScheduleKind: kind,
                isReminderEnabled: isReminderEnabled
            )
            modelContext.insert(alarm)
        }
        try modelContext.save()

        let calendar = Calendar.autoupdatingCurrent
        return try materializeUpcoming(
            for: [alarm],
            horizonDays: AlarmHorizon.notificationDays,
            calendar: calendar,
            now: now
        )
    }

    public func deleteAlarm(id: UUID) async throws -> [UUID] {
        let all = try modelContext.fetch(FetchDescriptor<Alarm>())
        guard let alarm = all.first(where: { $0.id == id }) else {
            throw SwiftDataAlarmRepositoryError.alarmNotFound
        }
        let pending = (alarm.instances ?? []).filter { $0.status == .pending }.map { $0.id }
        modelContext.delete(alarm)
        try modelContext.save()
        return pending
    }
}
