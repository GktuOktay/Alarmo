import CoreHaptics
import UIKit

/// Alarm çalarken sürekli tekrarlayan titreşim paterni yönetir.
/// Cihaz CoreHaptics desteklemiyorsa `UIImpactFeedbackGenerator` ile
/// periyodik vuruşa geçer.
@MainActor
final class RingingHaptics {

    private var engine: CHHapticEngine?
    private var player: CHHapticAdvancedPatternPlayer?
    private var fallbackTask: Task<Void, Never>?

    private static let supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics

    func start() {
        if Self.supportsHaptics {
            startCoreHaptics()
        } else {
            startFallback()
        }
    }

    func stop() {
        try? player?.stop(atTime: CHHapticTimeImmediate)
        player = nil
        try? engine?.stop()
        engine = nil
        fallbackTask?.cancel()
        fallbackTask = nil
    }

    // MARK: - CoreHaptics

    private func startCoreHaptics() {
        do {
            let e = try CHHapticEngine()
            e.isAutoShutdownEnabled = false
            e.stoppedHandler = { [weak self] _ in
                Task { @MainActor in self?.startCoreHaptics() }
            }
            try e.start()
            engine = e

            // Alarm paterni: güçlü vuruş + hafif titre (0.8 s döngü)
            let events: [CHHapticEvent] = [
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
                    ],
                    relativeTime: 0
                ),
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
                    ],
                    relativeTime: 0.05,
                    duration: 0.3
                ),
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)
                    ],
                    relativeTime: 0.5
                )
            ]

            let pattern = try CHHapticPattern(events: events, parameters: [])
            let p = try e.makeAdvancedPlayer(with: pattern)
            p.loopEnabled = true
            p.loopEnd = 0.8
            try p.start(atTime: CHHapticTimeImmediate)
            player = p
        } catch {
            startFallback()
        }
    }

    // MARK: - Fallback (iPhone SE 1. nesil vb.)

    private func startFallback() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.prepare()
        fallbackTask = Task { [weak self] in
            while !Task.isCancelled {
                generator.impactOccurred()
                try? await Task.sleep(for: .milliseconds(800))
                guard self != nil else { break }
            }
        }
    }
}
