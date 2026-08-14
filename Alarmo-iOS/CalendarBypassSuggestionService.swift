import EventKit
import Foundation

/// Phase 7 — opt-in EventKit-based bypass day suggestion.
///
/// Deployment target is iOS 17.0 (see `project.yml`), so this uses the modern
/// granular `EKEventStore.requestFullAccessToEvents()` API directly — no need
/// for the older `requestAccess(to:completion:)` continuation-wrapped path.
@MainActor
final class CalendarBypassSuggestionService {
    private let store = EKEventStore()

    /// Keywords (case-insensitive, Turkish + English) that mark an all-day event as a likely non-work day.
    nonisolated private static let nonWorkKeywords = [
        "izin", "tatil", "resmi tatil", "yıllık izin",
        "vacation", "holiday", "off", "pto", "leave"
    ]

    /// Requests full access to Calendar events. Returns `true` if access was granted.
    func requestAccess() async -> Bool {
        do {
            return try await store.requestFullAccessToEvents()
        } catch {
            return false
        }
    }

    /// Case- and diacritic-insensitive form. Plain `lowercased()` is wrong here: Turkish
    /// "İZİN" lowercases to "i̇zin" (i + combining dot), which never matches "izin".
    nonisolated private static func normalized(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// `nonisolated` because the matching loop below runs in a detached task: these are
    /// immutable `Sendable` constants, so reading them off the main actor is safe.
    nonisolated private static let normalizedKeywords = nonWorkKeywords.map(normalized)

    /// Returns the day-granularity `Date`s within `range` that contain an all-day
    /// event whose title matches one of the known non-work keywords.
    ///
    /// `events(matching:)` is a synchronous store read that can take hundreds of
    /// milliseconds on a large calendar, so it runs off the main actor.
    func likelyNonWorkDays(in range: DateInterval) async -> [Date] {
        guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { return [] }

        let calendar = Calendar.current
        return await Task.detached(priority: .userInitiated) {
            // A fresh store rather than the actor-bound one: `EKEventStore` is not
            // `Sendable`, and access is granted per process, not per instance.
            let store = EKEventStore()
            let predicate = store.predicateForEvents(
                withStart: range.start,
                end: range.end,
                calendars: nil
            )
            var matchedDays: Set<Date> = []
            for event in store.events(matching: predicate) where event.isAllDay {
                let title = Self.normalized(event.title ?? "")
                guard Self.normalizedKeywords.contains(where: { title.contains($0) }) else { continue }
                matchedDays.insert(calendar.startOfDay(for: event.startDate))
            }
            return matchedDays.sorted()
        }.value
    }
}
