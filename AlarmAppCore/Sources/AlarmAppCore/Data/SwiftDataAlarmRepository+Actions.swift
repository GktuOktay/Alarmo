import Foundation
import SwiftData

/// Kullanıcı aksiyonları: kapatma, erteleme, toplu iptal ve uyanma olayı.
extension SwiftDataAlarmRepository {
    @discardableResult
    public func cancelToday(groupId: UUID) async throws -> [UUID] {
        try cancelGroupToday(groupId: groupId, reason: .manualToday, now: Date())
    }

    @discardableResult
    public func cancelToday(alarmId: UUID) async throws -> [UUID] {
        try cancelAlarmToday(alarmId: alarmId, reason: .manualToday, now: Date())
    }

    @discardableResult
    public func handleWakeEvent(groupId: UUID, source: WakeSource, timestamp: Date) async throws -> [UUID] {
        let cal = Calendar.autoupdatingCurrent
        let dayStart = cal.startOfDay(for: timestamp)
        guard let dayEnd = cal.date(byAdding: .day, value: 1, to: dayStart) else { return [] }

        let groupExists = try fetchGroup(id: groupId) != nil
        guard groupExists else { return [] }

        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        let pending = all.filter {
            $0.alarm?.group?.id == groupId
                && $0.status == .pending
                && $0.scheduledDate >= dayStart
                && $0.scheduledDate < dayEnd
        }

        for instance in pending {
            instance.status = .cancelled
            instance.cancelledReason = .wakeWatch
            instance.updatedAt = timestamp
        }

        modelContext.insert(
            WakeEventLog(
                groupId: groupId,
                detectedAt: timestamp,
                source: source,
                confirmed: true
            )
        )
        try modelContext.save()
        return pending.map(\.id)
    }

    @discardableResult
    public func dismissAlarm(alarmId: UUID, instanceId: UUID, now: Date) async throws -> [UUID] {
        guard let instance = try fetchInstance(id: instanceId), instance.alarm?.id == alarmId else {
            // Missing locally (peer sync / already purged) — still report id for notification cancel.
            return [instanceId]
        }
        if instance.status == .cancelled || instance.status == .snoozed {
            return [instance.id]
        }
        instance.status = .cancelled
        instance.cancelledReason = .userDismiss
        instance.updatedAt = now
        try modelContext.save()
        return [instance.id]
    }

    public func snoozeAlarm(alarmId: UUID, instanceId: UUID, now: Date) async throws -> AlarmSchedule {
        let instance = try requireInstance(alarmId: alarmId, instanceId: instanceId)
        guard let alarm = instance.alarm else {
            throw SwiftDataAlarmRepositoryError.alarmNotFound
        }
        guard alarm.snoozeEnabled else {
            throw SwiftDataAlarmRepositoryError.snoozeDisabled
        }

        let fireDate = SnoozePolicy.fireDate(from: now, minutes: alarm.snoozeMinutes)
        return try materializeSnooze(
            instance: instance,
            alarm: alarm,
            fireDate: fireDate,
            now: now
        )
    }

    @discardableResult
    public func applyRemoteSnooze(
        alarmId: UUID,
        instanceId: UUID,
        fireDate: Date,
        now: Date
    ) async throws -> AlarmSchedule? {
        guard let instance = try fetchInstance(id: instanceId), instance.alarm?.id == alarmId else {
            return nil
        }
        if instance.status == .snoozed || instance.status == .cancelled {
            return nil
        }
        guard let alarm = instance.alarm else {
            throw SwiftDataAlarmRepositoryError.alarmNotFound
        }
        // Peer may snooze even if local snoozeEnabled was toggled off — honor the peer action.
        return try materializeSnooze(
            instance: instance,
            alarm: alarm,
            fireDate: fireDate,
            now: now
        )
    }

    private func materializeSnooze(
        instance: AlarmInstance,
        alarm: Alarm,
        fireDate: Date,
        now: Date
    ) throws -> AlarmSchedule {
        let calendar = Calendar.autoupdatingCurrent
        let day = calendar.startOfDay(for: fireDate)
        let comps = calendar.dateComponents([.hour, .minute], from: fireDate)
        let time = ClockTime(hour: comps.hour ?? 0, minute: comps.minute ?? 0)

        instance.status = .snoozed
        instance.cancelledReason = .snoozed
        instance.updatedAt = now

        let snoozed = AlarmInstance(
            scheduledDate: day,
            scheduledTime: time,
            status: .pending,
            updatedAt: now
        )
        snoozed.alarm = alarm
        modelContext.insert(snoozed)
        try modelContext.save()

        return AlarmSchedule(
            instanceId: snoozed.id,
            alarmId: alarm.id,
            fireDate: fireDate,
            soundId: alarm.soundId,
            soundVolume: alarm.soundVolume,
            isReminderEnabled: alarm.isReminderEnabled
        )
    }

    @discardableResult
    public func cancel(scope: BulkCancelScope, reason: CancelReason, now: Date) async throws -> [UUID] {
        switch scope {
        case .groupToday(let groupId):
            return try cancelGroupToday(groupId: groupId, reason: reason, now: now)
        case .allToday:
            return try cancelAllToday(reason: reason, now: now)
        case .allNextHours:
            let calendar = Calendar.autoupdatingCurrent
            let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
            let matching = all.filter { instance in
                guard instance.status == .pending else { return false }
                guard let fire = AlarmFireDate.make(
                    day: instance.scheduledDate,
                    time: instance.scheduledTime,
                    calendar: calendar
                ) else { return false }
                return scope.includesFireDate(fire, now: now)
            }
            if matching.isEmpty { return [] }
            return try cancel(instances: matching, reason: reason, at: now)
        }
    }

    public func countPendingInGroupToday(groupId: UUID, now: Date) async throws -> Int {
        _ = try requireGroup(id: groupId)
        let cal = Calendar.autoupdatingCurrent
        let start = cal.startOfDay(for: now)
        guard let end = cal.date(byAdding: .day, value: 1, to: start) else { return 0 }
        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        return all.filter { instance in
            instance.alarm?.group?.id == groupId
                && instance.status == .pending
                && instance.scheduledDate >= start
                && instance.scheduledDate < end
        }.count
    }

    /// Matches `cancelToday(groupId:)`: inserts a group skip exception for `now`'s day, then cancels pending.
    private func cancelGroupToday(groupId: UUID, reason: CancelReason, now: Date) throws -> [UUID] {
        let group = try requireGroup(id: groupId)
        let cal = Calendar.autoupdatingCurrent
        let start = cal.startOfDay(for: now)
        guard let end = cal.date(byAdding: .day, value: 1, to: start) else { return [] }

        modelContext.insert(
            AlarmException(
                group: group,
                alarmId: nil,
                type: .singleDay,
                startDate: start,
                action: .skip
            )
        )

        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        let matching = all.filter { instance in
            instance.alarm?.group?.id == groupId
                && instance.status == .pending
                && instance.scheduledDate >= start
                && instance.scheduledDate < end
        }
        if matching.isEmpty {
            try modelContext.save()
            return []
        }
        return try cancel(instances: matching, reason: reason, at: now)
    }

    /// Matches `cancelToday(alarmId:)`: inserts an alarm skip exception for `now`'s day, then cancels pending.
    private func cancelAlarmToday(alarmId: UUID, reason: CancelReason, now: Date) throws -> [UUID] {
        _ = try requireAlarm(id: alarmId)
        let cal = Calendar.autoupdatingCurrent
        let start = cal.startOfDay(for: now)
        guard let end = cal.date(byAdding: .day, value: 1, to: start) else { return [] }

        modelContext.insert(
            AlarmException(
                group: nil,
                alarmId: alarmId,
                type: .singleDay,
                startDate: start,
                action: .skip
            )
        )

        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        let matching = all.filter { instance in
            instance.alarm?.id == alarmId
                && instance.status == .pending
                && instance.scheduledDate >= start
                && instance.scheduledDate < end
        }
        if matching.isEmpty {
            try modelContext.save()
            return []
        }
        return try cancel(instances: matching, reason: reason, at: now)
    }

    /// Cancels all pending instances on `now`'s calendar day and inserts skip exceptions
    /// (group-level for grouped alarms, alarm-level for ungrouped) so rematerialization stays bypassed.
    private func cancelAllToday(reason: CancelReason, now: Date) throws -> [UUID] {
        let cal = Calendar.autoupdatingCurrent
        let start = cal.startOfDay(for: now)
        guard let end = cal.date(byAdding: .day, value: 1, to: start) else { return [] }

        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        let matching = all.filter { instance in
            instance.status == .pending
                && instance.scheduledDate >= start
                && instance.scheduledDate < end
        }

        var seenGroupIds = Set<UUID>()
        var seenUngroupedAlarmIds = Set<UUID>()
        for instance in matching {
            if let group = instance.alarm?.group {
                guard seenGroupIds.insert(group.id).inserted else { continue }
                modelContext.insert(
                    AlarmException(
                        group: group,
                        alarmId: nil,
                        type: .singleDay,
                        startDate: start,
                        action: .skip
                    )
                )
            } else if let alarmId = instance.alarm?.id {
                guard seenUngroupedAlarmIds.insert(alarmId).inserted else { continue }
                modelContext.insert(
                    AlarmException(
                        group: nil,
                        alarmId: alarmId,
                        type: .singleDay,
                        startDate: start,
                        action: .skip
                    )
                )
            }
        }

        if matching.isEmpty {
            return []
        }
        return try cancel(instances: matching, reason: reason, at: now)
    }

    private func fetchInstance(id: UUID) throws -> AlarmInstance? {
        try modelContext.fetch(FetchDescriptor<AlarmInstance>()).first { $0.id == id }
    }

    private func requireInstance(alarmId: UUID, instanceId: UUID) throws -> AlarmInstance {
        guard let instance = try fetchInstance(id: instanceId), instance.alarm?.id == alarmId else {
            throw SwiftDataAlarmRepositoryError.instanceNotFound
        }
        return instance
    }
}
