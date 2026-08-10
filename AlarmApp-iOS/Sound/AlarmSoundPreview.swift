import AVFoundation
import Foundation
import AlarmAppCore

@MainActor
final class AlarmSoundPreview {
    /// Previews cap at this length so leaving the sound picker open (or a long
    /// alarm sound file) can't play indefinitely.
    static let maxPreviewDuration: TimeInterval = 6

    private var player: AVAudioPlayer?
    private var stopTask: Task<Void, Never>?

    func play(soundId: String, volume: Double) {
        player?.stop()
        stopTask?.cancel()
        let sound = AlarmSoundCatalog.resolve(soundId)
        let fileName = sound.fileName ?? AlarmSoundCatalog.resolve(AlarmSoundCatalog.randomAssignableId()).fileName
        guard let fileName,
              let url = Bundle.main.url(forResource: fileName, withExtension: "caf")
        else {
            player = nil
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(contentsOf: url)
            player?.volume = Float(AlarmSoundCatalog.clampVolume(volume))
            player?.play()
        } catch {
            player = nil
            return
        }

        stopTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.maxPreviewDuration))
            guard !Task.isCancelled else { return }
            self?.stop()
        }
    }

    func setVolume(_ volume: Double) {
        player?.volume = Float(AlarmSoundCatalog.clampVolume(volume))
    }

    func stop() {
        player?.stop()
        player = nil
        stopTask?.cancel()
        stopTask = nil
    }
}
