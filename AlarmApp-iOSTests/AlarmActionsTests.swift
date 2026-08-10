import XCTest
import SwiftData
import AlarmAppCore
@testable import AlarmApp_iOS

/// Covers the app-level use case: persist → reconcile pending notifications → tell the
/// watch. These three steps used to be hand-written at every call site and drifted apart,
/// so the ordering and completeness are what's asserted here.
@MainActor
final class AlarmActionsTests: XCTestCase {
    private var calendar: Calendar { Calendar.autoupdatingCurrent }

    // MARK: - Dismiss

    func testDismissCancelsNotificationAndNotifiesWatch() async throws {
        let env = try Env()
        let seeded = try await env.seed(fireDate: Date().addingTimeInterval(60))

        try await env.actions.dismiss(alarmId: seeded.alarmId, instanceId: seeded.instanceId)

        XCTAssertEqual(env.scheduler.cancelledInstanceIds, [seeded.instanceId])
        XCTAssertEqual(env.sync.sent.count, 1)
        guard case .dismissApplied(let alarmId, let instanceId) = env.sync.sent[0] else {
            return XCTFail("beklenen: dismissApplied, gelen: \(env.sync.sent[0])")
        }
        XCTAssertEqual(alarmId, seeded.alarmId)
        XCTAssertEqual(instanceId, seeded.instanceId)
        XCTAssertEqual(env.sync.pushCount, 1, "bugünkü bağlam saate gönderilmeli")
    }

    func testDismissSchedulesNothingNew() async throws {
        let env = try Env()
        let seeded = try await env.seed(fireDate: Date().addingTimeInterval(60))

        try await env.actions.dismiss(alarmId: seeded.alarmId, instanceId: seeded.instanceId)

        XCTAssertTrue(env.scheduler.scheduled.isEmpty)
    }

    // MARK: - Snooze

    func testSnoozeReschedulesAtNewFireDateNotTheOriginalTime() async throws {
        // The watch used to put the alarm's *original* time in the snooze notification.
        let env = try Env()
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let seeded = try await env.seed(fireDate: now.addingTimeInterval(60), snoozeMinutes: 9)

        let schedule = try await env.actions.snooze(
            alarmId: seeded.alarmId,
            instanceId: seeded.instanceId,
            title: "Sabah",
            now: now
        )

        XCTAssertEqual(env.scheduler.cancelledInstanceIds, [seeded.instanceId])
        let scheduled = try XCTUnwrap(env.scheduler.scheduled.first)
        XCTAssertEqual(env.scheduler.scheduled.count, 1)
        XCTAssertEqual(scheduled.instanceId, schedule.instanceId)
        XCTAssertNotEqual(scheduled.instanceId, seeded.instanceId, "yeni bir örnek oluşmalı")
        XCTAssertEqual(scheduled.fireDate, schedule.fireDate)
        XCTAssertEqual(scheduled.title, "Sabah")
        XCTAssertFalse(scheduled.isQuiet)

        let expectedTime = AlarmNotificationText.timeText(for: schedule.fireDate)
        XCTAssertTrue(
            scheduled.body.contains(expectedTime),
            "bildirim gövdesi yeni uyanma saatini (\(expectedTime)) içermeli, gelen: \(scheduled.body)"
        )
    }

    func testSnoozeNotifiesWatchWithNewFireDate() async throws {
        let env = try Env()
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let seeded = try await env.seed(fireDate: now.addingTimeInterval(60))

        let schedule = try await env.actions.snooze(
            alarmId: seeded.alarmId,
            instanceId: seeded.instanceId,
            now: now
        )

        guard case .snoozeApplied(_, let instanceId, let fireDate) = env.sync.sent.first else {
            return XCTFail("beklenen: snoozeApplied, gelen: \(String(describing: env.sync.sent.first))")
        }
        XCTAssertEqual(instanceId, seeded.instanceId, "saat, eski örneği kapatabilmeli")
        XCTAssertEqual(fireDate, schedule.fireDate)
        XCTAssertEqual(env.sync.pushCount, 1)
    }

    func testSnoozeDisabledLeavesNothingScheduledOrSent() async throws {
        let env = try Env()
        let now = Date()
        let seeded = try await env.seed(fireDate: now.addingTimeInterval(60), snoozeEnabled: false)

        do {
            _ = try await env.actions.snooze(alarmId: seeded.alarmId, instanceId: seeded.instanceId, now: now)
            XCTFail("erteleme kapalıyken hata bekleniyordu")
        } catch {
            // Beklenen.
        }

        XCTAssertTrue(env.scheduler.scheduled.isEmpty)
        XCTAssertTrue(env.scheduler.cancelledInstanceIds.isEmpty, "başarısız ertelemede alarm susturulmamalı")
        XCTAssertTrue(env.sync.sent.isEmpty)
    }

    // MARK: - Bulk cancel

    func testCancelGroupTodayCancelsEveryInstanceAndAnnouncesScope() async throws {
        let env = try Env()
        let now = Date()
        let groupId = try await env.repository.createGroup(name: "Sabah")
        let first = try await env.seed(fireDate: now.addingTimeInterval(60), groupId: groupId)
        let second = try await env.seed(fireDate: now.addingTimeInterval(120), groupId: groupId)

        try await env.actions.cancel(scope: .groupToday(groupId), reason: .manualToday, now: now)

        XCTAssertEqual(
            Set(env.scheduler.cancelledInstanceIds),
            Set([first.instanceId, second.instanceId])
        )
        guard case .bulkCancelApplied(let scope, let timestamp) = env.sync.sent.first else {
            return XCTFail("beklenen: bulkCancelApplied, gelen: \(String(describing: env.sync.sent.first))")
        }
        XCTAssertEqual(scope, .groupToday(groupId))
        XCTAssertEqual(timestamp, now)
        XCTAssertEqual(env.sync.pushCount, 1)
    }

    // MARK: - Notification copy

    func testQuietReminderSchedulesWithoutSound() async throws {
        let env = try Env()
        let fireDate = Date().addingTimeInterval(600)
        let schedule = AlarmSchedule(
            instanceId: UUID(),
            alarmId: UUID(),
            fireDate: fireDate,
            soundId: "default",
            soundVolume: 1.0,
            isReminderEnabled: false
        )

        try await env.scheduler.schedule(schedule)

        let scheduled = try XCTUnwrap(env.scheduler.scheduled.first)
        XCTAssertTrue(scheduled.isQuiet, "hatırlatıcı kapalıysa sessiz bildirim planlanmalı")
    }

    func testScheduleAllSkipsPastRowsAndSurvivesAFailure() async throws {
        let env = try Env()
        let now = Date()
        let past = AlarmSchedule(
            instanceId: UUID(),
            alarmId: UUID(),
            fireDate: now.addingTimeInterval(-60),
            soundId: "default",
            soundVolume: 1.0
        )
        let failing = AlarmSchedule(
            instanceId: UUID(),
            alarmId: UUID(),
            fireDate: now.addingTimeInterval(60),
            soundId: "default",
            soundVolume: 1.0
        )
        let good = AlarmSchedule(
            instanceId: UUID(),
            alarmId: UUID(),
            fireDate: now.addingTimeInterval(120),
            soundId: "default",
            soundVolume: 1.0
        )
        env.scheduler.scheduleError = CocoaError(.fileNoSuchFile)

        await env.scheduler.scheduleAll([past, failing, good], now: now)

        XCTAssertEqual(
            env.scheduler.scheduled.map(\.instanceId),
            [good.instanceId],
            "geçmiş atlanmalı, bir satırın hatası kalanları iptal etmemeli"
        )
    }

    func testTimeTextIsZeroPadded() throws {
        var components = DateComponents()
        components.year = 2026
        components.month = 3
        components.day = 4
        components.hour = 6
        components.minute = 5
        let date = try XCTUnwrap(calendar.date(from: components))
        XCTAssertEqual(AlarmNotificationText.timeText(for: date), "06:05")
    }

    // MARK: - Test ortamı

    private struct Seeded {
        let alarmId: UUID
        let instanceId: UUID
    }

    private struct Env {
        let container: ModelContainer
        let repository: SwiftDataAlarmRepository
        let scheduler: SpyScheduler
        let sync: SpyPeerSync
        let actions: AlarmActions

        @MainActor
        init() throws {
            container = try ModelContainerFactory.makeInMemory()
            repository = SwiftDataAlarmRepository(modelContainer: container)
            scheduler = SpyScheduler()
            sync = SpyPeerSync()
            actions = AlarmActions(repository: repository, scheduler: scheduler, sync: sync)
        }

        func seed(
            fireDate: Date,
            snoozeEnabled: Bool = true,
            snoozeMinutes: Int = SnoozePolicy.defaultMinutes,
            groupId: UUID? = nil
        ) async throws -> Seeded {
            let calendar = Calendar.autoupdatingCurrent
            let day = calendar.startOfDay(for: fireDate)
            let comps = calendar.dateComponents([.hour, .minute], from: fireDate)
            let time = ClockTime(hour: comps.hour ?? 0, minute: comps.minute ?? 0)
            let weekday = Weekday.from(
                calendarWeekday: calendar.component(.weekday, from: fireDate)
            ) ?? .monday
            let stamp = Date()

            let prepared = PreparedAlarm(
                id: UUID(),
                title: "Test",
                time: time,
                daysOfWeek: [weekday],
                soundId: "default",
                soundVolume: 1.0,
                groupId: groupId,
                endsOn: day,
                snoozeEnabled: snoozeEnabled,
                snoozeMinutes: snoozeMinutes,
                isWakeSchedule: false,
                createdAt: stamp,
                updatedAt: stamp,
                instances: [PreparedInstanceSpec(scheduledDate: day, scheduledTime: time)]
            )
            let result = try await repository.createAlarm(from: prepared)
            let matching = result.schedules.first {
                abs($0.fireDate.timeIntervalSince(fireDate)) < 60
            }
            return Seeded(
                alarmId: result.alarmId,
                instanceId: matching?.instanceId ?? result.schedules[0].instanceId
            )
        }
    }
}
