import XCTest
@testable import AlarmAppCore

final class TodayWidgetSummaryTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        return calendar
    }

    private func date(_ hour: Int, _ minute: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 8, day: 13, hour: hour, minute: minute))!
    }

    private func instance(_ hour: Int, _ minute: Int, status: AlarmStatus = .pending) -> InstanceSummary {
        InstanceSummary(
            id: UUID(),
            alarmId: UUID(),
            time: ClockTime(hour: hour, minute: minute),
            status: status
        )
    }

    private func context(
        _ groups: [ActiveGroupSummary],
        wakeGroupId: UUID? = nil
    ) -> TodayContext {
        TodayContext(date: date(0, 0), activeGroups: groups, wakeGroupId: wakeGroupId)
    }

    func testNilContextIsEmpty() {
        let summary = TodayWidgetSummary.make(from: nil, now: date(6, 0), calendar: calendar)
        XCTAssertEqual(summary.state, .empty)
    }

    func testIdleBeforeAnyAlarmFires() {
        let group = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0), instance(7, 10), instance(7, 20)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([group]),
            now: date(6, 30),
            calendar: calendar
        )

        XCTAssertEqual(summary.state, .idle)
        XCTAssertEqual(summary.groupName, "Sabah")
        XCTAssertEqual(summary.nextTime, ClockTime(hour: 7, minute: 0))
        XCTAssertEqual(summary.groupRemaining.count, 3)
    }

    func testAlarmAtItsExactTimeStillCounts() {
        let group = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0), instance(7, 10)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([group]),
            now: date(7, 0),
            calendar: calendar
        )

        XCTAssertEqual(summary.state, .idle)
        XCTAssertEqual(summary.nextTime, ClockTime(hour: 7, minute: 0))
    }

    /// The snapshot never carries `.fired`, so an overdue pending instance is
    /// the only evidence that an alarm has already gone off.
    func testOverduePendingAlarmOpensWakeWindow() {
        let group = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0), instance(7, 10), instance(7, 20)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([group]),
            now: date(7, 5),
            calendar: calendar
        )

        XCTAssertEqual(summary.state, .wakeWindow)
        XCTAssertEqual(summary.groupRemaining, [ClockTime(hour: 7, minute: 10), ClockTime(hour: 7, minute: 20)])
    }

    func testStaleOverdueAlarmDoesNotKeepWakeWindowOpen() {
        let group = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0), instance(18, 0)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([group]),
            now: date(15, 0),
            calendar: calendar
        )

        XCTAssertEqual(summary.state, .idle)
        XCTAssertEqual(summary.nextTime, ClockTime(hour: 18, minute: 0))
    }

    func testOverdueWithNothingLeftIsDoneNotWakeWindow() {
        let group = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([group]),
            now: date(7, 30),
            calendar: calendar
        )

        XCTAssertEqual(summary.state, .done)
    }

    func testWakeGroupWinsOverAnEarlierGroup() {
        let medication = ActiveGroupSummary(
            id: UUID(),
            name: "İlaç",
            remainingInstances: [instance(6, 0)]
        )
        let wake = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([medication, wake], wakeGroupId: wake.id),
            now: date(5, 0),
            calendar: calendar
        )

        XCTAssertEqual(summary.groupName, "Sabah")
        // The list still shows both, earliest first — only the headline group
        // is opinionated.
        XCTAssertEqual(summary.allRemaining.map(\.groupName), ["İlaç", "Sabah"])
        XCTAssertTrue(summary.allRemaining[0].isNext)
        XCTAssertFalse(summary.allRemaining[1].isNext)
    }

    func testOverdueGroupOutranksWakeGroup() {
        let wake = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0)]
        )
        let gym = ActiveGroupSummary(
            id: UUID(),
            name: "Spor",
            remainingInstances: [instance(5, 30), instance(5, 45)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([wake, gym], wakeGroupId: wake.id),
            now: date(5, 35),
            calendar: calendar
        )

        XCTAssertEqual(summary.state, .wakeWindow)
        XCTAssertEqual(summary.groupName, "Spor")
    }

    func testCancelledInstancesAreIgnored() {
        let group = ActiveGroupSummary(
            id: UUID(),
            name: "Sabah",
            remainingInstances: [instance(7, 0, status: .cancelled), instance(7, 30)]
        )
        let summary = TodayWidgetSummary.make(
            from: context([group]),
            now: date(6, 0),
            calendar: calendar
        )

        XCTAssertEqual(summary.groupRemaining, [ClockTime(hour: 7, minute: 30)])
    }

    func testDayWithNothingScheduledIsEmpty() {
        let group = ActiveGroupSummary(id: UUID(), name: "Sabah", remainingInstances: [])
        let summary = TodayWidgetSummary.make(
            from: context([group]),
            now: date(9, 0),
            calendar: calendar
        )

        XCTAssertEqual(summary.state, .empty)
    }
}
