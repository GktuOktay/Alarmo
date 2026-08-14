import Foundation

/// View model the home-screen widgets render from. Derived purely from the
/// `TodayContext` snapshot that `SharedTodayContextStore` leaves in the App
/// Group, so the widget process never opens SwiftData.
///
/// Lives in Core (no SwiftUI import) for the same reason the rest of the domain
/// does: the state machine below is the part that can be wrong, and it should be
/// testable without launching a simulator.
public struct TodayWidgetSummary: Equatable, Sendable {
    /// What the widget is saying right now. The order matters to the UI: only
    /// `wakeWindow` shows an action, everything else is passive.
    public enum State: Equatable, Sendable {
        /// Alarms are scheduled and none has fired yet.
        case idle
        /// An alarm in the wake group has fired and siblings are still pending —
        /// this is the only moment the confirm affordance is worth showing.
        case wakeWindow
        /// Every alarm for the group has fired or been cancelled.
        case done
        /// Nothing scheduled at all.
        case empty
    }

    /// One remaining alarm, flattened out of its group for list rendering.
    public struct Item: Equatable, Sendable, Identifiable {
        public var id: UUID
        public var time: ClockTime
        public var groupName: String
        public var isNext: Bool

        public init(id: UUID, time: ClockTime, groupName: String, isNext: Bool) {
            self.id = id
            self.time = time
            self.groupName = groupName
            self.isNext = isNext
        }
    }

    public var state: State
    /// Group the small/medium widgets speak for: the wake group when there is
    /// one, otherwise whichever group owns the earliest remaining alarm.
    public var groupId: UUID?
    public var groupName: String?
    /// Earliest remaining alarm in `groupId`.
    public var nextTime: ClockTime?
    /// Remaining alarms in `groupId` only — drives the "4 alarm" count.
    public var groupRemaining: [ClockTime]
    /// Remaining alarms across every group, time-ordered. Large widget list.
    public var allRemaining: [Item]

    public init(
        state: State,
        groupId: UUID? = nil,
        groupName: String? = nil,
        nextTime: ClockTime? = nil,
        groupRemaining: [ClockTime] = [],
        allRemaining: [Item] = []
    ) {
        self.state = state
        self.groupId = groupId
        self.groupName = groupName
        self.nextTime = nextTime
        self.groupRemaining = groupRemaining
        self.allRemaining = allRemaining
    }

    public static let empty = TodayWidgetSummary(state: .empty)

    /// Builds the summary for a given wall-clock moment.
    ///
    /// `now` is a parameter rather than `Date()` because the widget timeline
    /// pre-renders entries for future moments — the same snapshot is asked
    /// "what do you look like at 07:10?" long before 07:10 arrives.
    public static func make(
        from context: TodayContext?,
        now: Date,
        calendar: Calendar = .autoupdatingCurrent
    ) -> TodayWidgetSummary {
        guard let context, !context.activeGroups.isEmpty else { return .empty }

        let components = calendar.dateComponents([.hour, .minute], from: now)
        let nowTime = ClockTime(hour: components.hour ?? 0, minute: components.minute ?? 0)

        // The snapshot carries pending instances only — `todayContext()` filters
        // on `.pending`, so a fired alarm simply disappears from it. That makes
        // "already rang" detectable a different way: a still-pending instance
        // whose time is in the past has rung and nobody has dealt with it yet.
        // That overdue state *is* the wake window.
        var remainingByGroup: [UUID: [InstanceSummary]] = [:]
        var overdueGroups: Set<UUID> = []
        for group in context.activeGroups {
            let pending = group.remainingInstances
                .filter { $0.status == .pending }
                .sorted { $0.time < $1.time }
            let remaining = pending.filter { $0.time >= nowTime }
            if !remaining.isEmpty {
                remainingByGroup[group.id] = remaining
            }
            // Bounded look-back: without it, an instance the app never got round
            // to updating would keep the confirm button on screen all day.
            let overdue = pending.contains { instance in
                let delta = nowTime.minutesFromMidnight - instance.time.minutesFromMidnight
                return delta > 0 && delta <= overdueWindowMinutes
            }
            if overdue {
                overdueGroups.insert(group.id)
            }
        }

        let primary = primaryGroup(
            context: context,
            remainingByGroup: remainingByGroup,
            overdueGroups: overdueGroups
        )

        var allRemaining: [Item] = []
        for group in context.activeGroups {
            for instance in remainingByGroup[group.id] ?? [] {
                allRemaining.append(
                    Item(id: instance.id, time: instance.time, groupName: group.name, isNext: false)
                )
            }
        }
        allRemaining.sort { $0.time < $1.time }
        if !allRemaining.isEmpty {
            allRemaining[0].isNext = true
        }

        guard let primary else {
            // Nothing left today. `done` only if an alarm actually rang —
            // otherwise the day simply has no alarms and `empty` is honest.
            return TodayWidgetSummary(state: overdueGroups.isEmpty ? .empty : .done)
        }

        let remaining = remainingByGroup[primary.id] ?? []
        // Confirming is only worth offering while there is still something to
        // silence; an overdue alarm with nothing after it is just `done`.
        let state: State = overdueGroups.contains(primary.id) && !remaining.isEmpty
            ? .wakeWindow
            : (remaining.isEmpty ? .done : .idle)

        return TodayWidgetSummary(
            state: state,
            groupId: primary.id,
            groupName: primary.name,
            nextTime: remaining.first?.time,
            groupRemaining: remaining.map(\.time),
            allRemaining: allRemaining
        )
    }

    /// How long after its scheduled time an untouched alarm still counts as
    /// "just rang". Two hours covers a slow morning without letting a stale
    /// snapshot keep the confirm button up until midnight.
    static let overdueWindowMinutes = 120

    /// A group with an overdue alarm wins outright — that is where the confirm
    /// action belongs. Then the wake group, then the earliest alarm.
    private static func primaryGroup(
        context: TodayContext,
        remainingByGroup: [UUID: [InstanceSummary]],
        overdueGroups: Set<UUID>
    ) -> ActiveGroupSummary? {
        if let group = context.activeGroups.first(where: {
            overdueGroups.contains($0.id) && remainingByGroup[$0.id] != nil
        }) {
            return group
        }
        if let wakeGroupId = context.wakeGroupId,
           remainingByGroup[wakeGroupId] != nil,
           let group = context.activeGroups.first(where: { $0.id == wakeGroupId })
        {
            return group
        }
        return context.activeGroups
            .filter { remainingByGroup[$0.id] != nil }
            .min { lhs, rhs in
                guard let l = remainingByGroup[lhs.id]?.first?.time,
                      let r = remainingByGroup[rhs.id]?.first?.time
                else { return false }
                return l < r
            }
    }
}
