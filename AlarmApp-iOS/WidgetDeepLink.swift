import Foundation

/// Routes the `alarmo://` URLs the home-screen widgets open.
///
/// Parsing is split from handling so it can be tested without a running app:
/// a malformed link must land on `.openAlarms` rather than silently cancelling
/// the wrong group.
enum WidgetDeepLink: Equatable {
    case confirmWake(groupId: UUID)
    case openAlarms

    static let scheme = "alarmo"

    init?(url: URL) {
        guard url.scheme == Self.scheme else { return nil }

        // URL(string: "alarmo://wake-confirm/UUID") puts "wake-confirm" in
        // `host` and the id in `pathComponents`, not in `pathComponents` alone.
        switch url.host {
        case "wake-confirm":
            let identifier = url.pathComponents.first { $0 != "/" }
            guard let identifier, let groupId = UUID(uuidString: identifier) else { return nil }
            self = .confirmWake(groupId: groupId)
        case "alarms":
            self = .openAlarms
        default:
            return nil
        }
    }
}
