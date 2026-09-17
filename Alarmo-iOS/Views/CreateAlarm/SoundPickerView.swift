import SwiftUI
import AlarmoCore

struct SoundPickerView: View {
    @Binding var soundId: String
    @Binding var soundVolumePercent: Double
    let soundPreview: AlarmSoundPreview

    @State private var remoteSounds: [RemoteSoundMeta] = []
    @State private var downloadingIds: Set<String> = []
    @State private var downloadedIds: Set<String> = []
    @State private var fetchError: String?

    var body: some View {
        Form {
            Section {
                Picker("create.sound_section", selection: $soundId) {
                    ForEach(AlarmSoundCatalog.all) { sound in
                        Text(LocalizedStringKey(sound.displayNameKey)).tag(sound.id)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: soundId) { _, newId in
                    soundPreview.play(
                        soundId: newId,
                        volume: soundVolumePercent / 100
                    )
                    AnalyticsService.logSoundPreviewed(soundId: newId)
                }
                .sensoryFeedback(.selection, trigger: soundId)

                VStack(alignment: .leading) {
                    Text("create.sound_volume")
                    Slider(
                        value: $soundVolumePercent,
                        in: 0...100,
                        step: 1,
                        onEditingChanged: { isEditing in
                            if isEditing {
                                soundPreview.play(soundId: soundId, volume: soundVolumePercent / 100)
                            }
                        }
                    )
                    .onChange(of: soundVolumePercent) { _, newValue in
                        soundPreview.setVolume(newValue / 100)
                    }
                }
                Text("create.sound_volume_footer")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if !remoteSounds.isEmpty {
                Section {
                    ForEach(remoteSounds) { sound in
                        RemoteSoundRow(
                            sound: sound,
                            isSelected: soundId == sound.id,
                            isDownloaded: downloadedIds.contains(sound.id),
                            isDownloading: downloadingIds.contains(sound.id)
                        ) {
                            if downloadedIds.contains(sound.id) {
                                soundId = sound.id
                                let url = remoteLocalURL(for: sound)
                                soundPreview.play(url: url, volume: soundVolumePercent / 100)
                                AnalyticsService.logSoundPreviewed(soundId: sound.id)
                            } else {
                                Task { await downloadSound(sound) }
                            }
                        }
                    }
                } header: {
                    Text("create.sound_extra")
                } footer: {
                    if let fetchError {
                        Text(fetchError)
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .navigationTitle(Text("create.sound_section"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task { await loadRemoteSounds() }
        }
        .onDisappear {
            soundPreview.stop()
        }
    }

    private func remoteLocalURL(for sound: RemoteSoundMeta) -> URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("RemoteSounds")
            .appendingPathComponent("\(sound.id).caf")
    }

    private func loadRemoteSounds() async {
        do {
            let sounds = try await RemoteSoundCatalog.shared.fetchAvailableSounds()
            let docs = FileManager.default
                .urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("RemoteSounds")
            let downloaded = sounds.filter {
                FileManager.default.fileExists(atPath: docs.appendingPathComponent("\($0.id).caf").path)
            }.map(\.id)
            await MainActor.run {
                remoteSounds = sounds
                downloadedIds = Set(downloaded)
            }
        } catch {
            await MainActor.run {
                fetchError = error.localizedDescription
            }
        }
    }

    private func downloadSound(_ sound: RemoteSoundMeta) async {
        await MainActor.run { downloadingIds.insert(sound.id) }
        do {
            _ = try await RemoteSoundCatalog.shared.download(sound: sound)
            await MainActor.run {
                downloadingIds.remove(sound.id)
                downloadedIds.insert(sound.id)
                soundId = sound.id
                soundPreview.play(url: remoteLocalURL(for: sound), volume: soundVolumePercent / 100)
            }
        } catch {
            await MainActor.run {
                downloadingIds.remove(sound.id)
                fetchError = error.localizedDescription
            }
        }
    }
}

private struct RemoteSoundRow: View {
    let sound: RemoteSoundMeta
    let isSelected: Bool
    let isDownloaded: Bool
    let isDownloading: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(LocalizedStringKey(sound.nameKey))
                    .foregroundStyle(.primary)
                Spacer()
                if isDownloading {
                    ProgressView()
                        .controlSize(.small)
                } else if isDownloaded {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.tint)
                    }
                } else {
                    Image(systemName: "icloud.and.arrow.down")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
