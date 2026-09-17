import Foundation
import SwiftData

/// Okuma tarafı: bugünkü bağlam, listeler, takvim örnekleri ve ileri tarihli materyalizasyon.
extension SwiftDataAlarmRepository {
    public func todayContext() async throws -> TodayContext {
        let cal = Calendar.autoupdatingCurrent
        let now = Date()
        let today = cal.startOfDay(for: now)
        guard let tomorrow = cal.date(byAdding: .day, value: 1, to: today) else {
            return TodayContext(date: today, activeGroups: [])
        }

        let groups = try modelContext.fetch(FetchDescriptor<AlarmGroup>())
        var summaries: [ActiveGroupSummary] = []
        for group in groups where group.isActive {
            let allInstances: [AlarmInstance] = (group.alarms ?? []).flatMap { $0.instances ?? [] }
            let todayInstances = allInstances.filter {
                $0.status == .pending && $0.scheduledDate >= today && $0.scheduledDate < tomorrow
            }
            let remaining: [InstanceSummary] = todayInstances
                .sorted { $0.scheduledTime < $1.scheduledTime }
                .compactMap { instance in
                    guard let alarmId = instance.alarm?.id else { return nil }
                    return InstanceSummary(
                        id: instance.id,
                        alarmId: alarmId,
                        time: instance.scheduledTime,
                        status: instance.status
                    )
                }
            if !remaining.isEmpty {
                summaries.append(
                    ActiveGroupSummary(id: group.id, name: group.name, remainingInstances: remaining)
                )
            }
        }

        let alarms = try modelContext.fetch(FetchDescriptor<Alarm>())
        let wake = alarms.first(where: { $0.isActive && $0.isWakeSchedule })
        let nextWake = wake.flatMap {
            WakeScheduleFireDate.next(time: $0.time, now: now, calendar: cal)
        }
        return TodayContext(
            date: today,
            activeGroups: summaries,
            wakeAlarmId: wake?.id,
            wakeGroupId: wake?.group?.id,
            nextWakeFireDate: nextWake
        )
    }

    public func fetchActiveAlarms() async throws -> [AlarmSummary] {
        let alarms = try modelContext.fetch(FetchDescriptor<Alarm>())
        return alarms.filter(\.isActive).map { alarm in
            AlarmSummary(
                id: alarm.id,
                title: alarm.title,
                time: alarm.time,
                daysOfWeek: alarm.daysOfWeek,
                soundId: alarm.soundId,
                soundVolume: alarm.soundVolume,
                isActive: alarm.isActive,
                snoozeEnabled: alarm.snoozeEnabled,
                snoozeMinutes: alarm.snoozeMinutes,
                isWakeSchedule: alarm.isWakeSchedule,
                groupId: alarm.group?.id,
                groupName: alarm.group?.name
            )
        }
    }

    public func fetchActiveGroups() async throws -> [AlarmGroupSummary] {
        let groups = try modelContext.fetch(FetchDescriptor<AlarmGroup>())
        return groups.filter(\.isActive).map {
            AlarmGroupSummary(
                id: $0.id,
                name: $0.name,
                isActive: $0.isActive,
                alarmCount: $0.alarms?.count ?? 0
            )
        }
    }

    public func instances(on day: Date) async throws -> [DayAlarmItem] {
        let cal = Calendar.autoupdatingCurrent
        let dayStart = cal.startOfDay(for: day)
        let alarms = try modelContext.fetch(FetchDescriptor<Alarm>())
        let exceptions = try fetchExceptionTuples()
        let statusMap = try statusMapByAlarmAndDay(calendar: cal)

        let snapshots = alarms.map(Self.snapshot(from:))
        let occurrences = AlarmOccurrenceExpander.expand(
            alarms: snapshots,
            exceptions: exceptions,
            from: dayStart,
            to: dayStart,
            statuses: statusMap,
            calendar: cal
        )

        return occurrences.map { occ in
            let resolvedId = (try? instanceId(alarmId: occ.alarmId, day: occ.dayStart, calendar: cal)) ?? occ.alarmId
            return DayAlarmItem(
                instanceId: resolvedId,
                alarmId: occ.alarmId,
                groupId: occ.groupId,
                title: occ.title,
                time: occ.time,
                status: occ.status,
                groupName: occ.groupName
            )
        }
    }

    @discardableResult
    public func extendOpenEndedSchedules(
        horizonDays: Int = AlarmHorizon.notificationDays,
        calendar: Calendar = .autoupdatingCurrent,
        now: Date = Date()
    ) async throws -> [AlarmSchedule] {
        let alarms = try modelContext.fetch(FetchDescriptor<Alarm>()).filter(\.isActive)
        return try materializeUpcoming(
            for: alarms,
            horizonDays: horizonDays,
            calendar: calendar,
            now: now
        )
    }

    /// Dosyalar arası kullanıldığı için `private` değil; modül dışına açık değil.
    func materializeUpcoming(
        for alarms: [Alarm],
        horizonDays: Int,
        calendar: Calendar,
        now: Date
    ) throws -> [AlarmSchedule] {
        guard horizonDays > 0 else { return [] }
        var cal = calendar
        cal.timeZone = calendar.timeZone
        let start = cal.startOfDay(for: now)
        guard let lastDay = cal.date(byAdding: .day, value: horizonDays - 1, to: start) else { return [] }

        let exceptions = try fetchExceptionTuples()
        var newSchedules: [AlarmSchedule] = []
        let stamp = now

        for alarm in alarms where alarm.isActive {
            let snapshot = Self.snapshot(from: alarm)
            let existingDays = Set((alarm.instances ?? []).map { cal.startOfDay(for: $0.scheduledDate) })
            let occurrences = AlarmOccurrenceExpander.expand(
                alarms: [snapshot],
                exceptions: exceptions,
                from: start,
                to: lastDay,
                calendar: cal
            )
            for occ in occurrences where !existingDays.contains(occ.dayStart) {
                let instance = AlarmInstance(
                    scheduledDate: occ.dayStart,
                    scheduledTime: alarm.time,
                    status: .pending,
                    updatedAt: stamp
                )
                instance.alarm = alarm
                modelContext.insert(instance)
                if let fire = AlarmFireDate.make(day: occ.dayStart, time: alarm.time, calendar: cal), fire > now {
                    newSchedules.append(AlarmSchedule(
                        instanceId: instance.id,
                        alarmId: alarm.id,
                        fireDate: fire,
                        soundId: alarm.soundId,
                        soundVolume: alarm.soundVolume,
                        isReminderEnabled: alarm.isReminderEnabled
                    ))
                }
            }
        }

        if !newSchedules.isEmpty {
            try modelContext.save()
        }
        return newSchedules
    }

    private func fetchExceptionTuples() throws -> [BypassExceptionTuple] {
        try modelContext.fetch(FetchDescriptor<AlarmException>()).map {
            (
                alarmId: $0.alarmId,
                groupId: $0.group?.id,
                start: $0.startDate,
                end: $0.endDate,
                action: $0.action,
                type: $0.type
            )
        }
    }

    private func statusMapByAlarmAndDay(calendar: Calendar) throws -> [UUID: [Date: AlarmStatus]] {
        var map: [UUID: [Date: AlarmStatus]] = [:]
        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        for instance in all {
            guard let alarmId = instance.alarm?.id else { continue }
            let day = calendar.startOfDay(for: instance.scheduledDate)
            map[alarmId, default: [:]][day] = instance.status
        }
        return map
    }

    private func instanceId(alarmId: UUID, day: Date, calendar: Calendar) throws -> UUID? {
        let dayStart = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return nil }
        return try modelContext.fetch(FetchDescriptor<AlarmInstance>()).first {
            $0.alarm?.id == alarmId
                && $0.scheduledDate >= dayStart
                && $0.scheduledDate < end
        }?.id
    }

    private static func snapshot(from alarm: Alarm) -> AlarmPatternSnapshot {
        AlarmPatternSnapshot(
            id: alarm.id,
            title: alarm.title,
            time: alarm.time,
            daysOfWeek: alarm.daysOfWeek,
            isActive: alarm.isActive,
            endsOn: alarm.endsOn,
            createdAt: alarm.createdAt,
            groupId: alarm.group?.id,
            groupName: alarm.group?.name
        )
    }
}
