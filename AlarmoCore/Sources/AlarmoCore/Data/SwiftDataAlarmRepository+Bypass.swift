import Foundation
import SwiftData

/// Gün atlama (bypass): tarih aralıkları, istisnalar ve süresi geçmiş kayıtların temizliği.
extension SwiftDataAlarmRepository {
    @discardableResult
    public func bypassDays(groupId: UUID, from startDay: Date, to endDay: Date) async throws -> [UUID] {
        let group = try requireGroup(id: groupId)
        let cal = Calendar.autoupdatingCurrent
        let draft = BypassAlarms.draft(from: startDay, to: endDay, target: .group(groupId), calendar: cal)
        let rangeStart = draft.startDate
        let rangeLast = BypassAlarms.lastCoveredDay(
            start: draft.startDate,
            end: draft.endDate,
            type: draft.type,
            calendar: cal
        )
        guard let rangeEndExclusive = cal.date(byAdding: .day, value: 1, to: rangeLast) else { return [] }

        let exception = AlarmException(
            group: group,
            alarmId: nil,
            type: draft.type,
            startDate: draft.startDate,
            endDate: draft.endDate,
            action: .skip
        )
        modelContext.insert(exception)

        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        let matching = all.filter {
            $0.alarm?.group?.id == groupId
                && $0.status == .pending
                && $0.scheduledDate >= rangeStart
                && $0.scheduledDate < rangeEndExclusive
        }
        return try cancel(instances: matching, reason: .exception)
    }

    @discardableResult
    public func bypassDays(alarmId: UUID, from startDay: Date, to endDay: Date) async throws -> [UUID] {
        _ = try requireAlarm(id: alarmId)
        let cal = Calendar.autoupdatingCurrent
        let draft = BypassAlarms.draft(from: startDay, to: endDay, target: .alarm(alarmId), calendar: cal)
        let rangeStart = draft.startDate
        let rangeLast = BypassAlarms.lastCoveredDay(
            start: draft.startDate,
            end: draft.endDate,
            type: draft.type,
            calendar: cal
        )
        guard let rangeEndExclusive = cal.date(byAdding: .day, value: 1, to: rangeLast) else { return [] }

        let exception = AlarmException(
            group: nil,
            alarmId: alarmId,
            type: draft.type,
            startDate: draft.startDate,
            endDate: draft.endDate,
            action: .skip
        )
        modelContext.insert(exception)

        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        let matching = all.filter {
            $0.alarm?.id == alarmId
                && $0.status == .pending
                && $0.scheduledDate >= rangeStart
                && $0.scheduledDate < rangeEndExclusive
        }
        return try cancel(instances: matching, reason: .exception)
    }

    @discardableResult
    public func bypassDay(groupId: UUID, day: Date) async throws -> [UUID] {
        try await bypassDays(groupId: groupId, from: day, to: day)
    }

    @discardableResult
    public func bypassDay(alarmId: UUID, day: Date) async throws -> [UUID] {
        try await bypassDays(alarmId: alarmId, from: day, to: day)
    }

    @discardableResult
    public func purgeExpiredExceptions(asOf now: Date = Date()) async throws -> Int {
        let cal = Calendar.autoupdatingCurrent
        let all = try modelContext.fetch(FetchDescriptor<AlarmException>())
        var removed = 0
        for exception in all {
            let past = BypassAlarms.isFullyPast(
                start: exception.startDate,
                end: exception.endDate,
                type: exception.type,
                asOf: now,
                calendar: cal
            )
            guard past else { continue }
            modelContext.delete(exception)
            removed += 1
        }
        if removed > 0 {
            try modelContext.save()
        }
        return removed
    }

    public func skipWeek(groupId: UUID, weekStart: Date) async throws {
        let group = try requireGroup(id: groupId)
        let cal = Calendar.autoupdatingCurrent
        let start = cal.startOfDay(for: weekStart)
        guard let end = cal.date(byAdding: .day, value: 7, to: start) else { return }

        let exception = AlarmException(
            group: group,
            type: .weeklyOverride,
            startDate: start,
            endDate: cal.date(byAdding: .second, value: -1, to: end),
            action: .skip
        )
        modelContext.insert(exception)

        let all = try modelContext.fetch(FetchDescriptor<AlarmInstance>())
        let now = Date()
        for instance in all where instance.alarm?.group?.id == groupId
            && instance.status == .pending
            && instance.scheduledDate >= start
            && instance.scheduledDate < end
        {
            instance.status = .cancelled
            instance.cancelledReason = .manualWeek
            instance.updatedAt = now
        }
        try modelContext.save()
    }

    public func scheduleException(_ draft: AlarmExceptionDraft) async throws {
        let group: AlarmGroup?
        if let groupId = draft.groupId {
            group = try requireGroup(id: groupId)
        } else {
            group = nil
        }
        if let alarmId = draft.alarmId {
            _ = try requireAlarm(id: alarmId)
        }
        let exception = AlarmException(
            id: draft.id,
            group: group,
            alarmId: draft.alarmId,
            type: draft.type,
            startDate: draft.startDate,
            endDate: draft.endDate,
            action: draft.action,
            replacementGroupId: draft.replacementGroupId
        )
        modelContext.insert(exception)
        try modelContext.save()
    }

    public func isDayBypassed(alarmId: UUID, groupId: UUID?, day: Date) async throws -> Bool {
        let exceptions = try modelContext.fetch(FetchDescriptor<AlarmException>())
        let tuples = exceptions.map {
            (
                alarmId: $0.alarmId,
                groupId: $0.group?.id,
                start: $0.startDate,
                end: $0.endDate,
                action: $0.action,
                type: $0.type
            )
        }
        return BypassAlarms.isSkipped(
            day: day,
            alarmId: alarmId,
            groupId: groupId,
            exceptions: tuples
        )
    }
}
