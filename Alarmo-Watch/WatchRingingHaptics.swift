import WatchKit

/// Alarm çalarken Watch'ta sürekli titreşim üretir.
/// WKInterfaceDevice.play() tek vuruş yaptığından Task loop ile tekrarlanır.
@MainActor
final class WatchRingingHaptics {
    private var task: Task<Void, Never>?

    func start() {
        task = Task { [weak self] in
            while !Task.isCancelled {
                WKInterfaceDevice.current().play(.notification)
                try? await Task.sleep(for: .milliseconds(1000))
                guard self != nil else { break }
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}
