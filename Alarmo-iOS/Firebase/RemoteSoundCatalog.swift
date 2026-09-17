import FirebaseRemoteConfig
import FirebaseStorage
import Foundation
import AlarmoCore

/// Remote Config'den yeni alarm sesi metadatası çeker,
/// Firebase Storage'dan ses dosyasını indirir ve
/// uygulama Documents klasörüne kaydeder.
actor RemoteSoundCatalog {
    static let shared = RemoteSoundCatalog()

    private let remoteConfig = RemoteConfig.remoteConfig()
    private let storage = Storage.storage()

    private init() {
        let settings = RemoteConfigSettings()
        #if DEBUG
        settings.minimumFetchInterval = 0
        #else
        settings.minimumFetchInterval = 3600
        #endif
        remoteConfig.configSettings = settings

        // Uygulamada sesin henüz hiç çekilmemiş olması durumunda
        // gösterilecek varsayılan değer: boş liste.
        remoteConfig.setDefaults(["extra_sounds": "[]" as NSObject])
    }

    // MARK: - Metadata

    /// Remote Config'den ek ses listesini döner.
    /// Her öğe: { "id": "forest_birds", "name_key": "sound.forest_birds", "path": "sounds/forest_birds.caf" }
    func fetchAvailableSounds() async throws -> [RemoteSoundMeta] {
        try await remoteConfig.fetch(withExpirationDuration: remoteConfig.configSettings.minimumFetchInterval)
        try await remoteConfig.activate()
        let json = remoteConfig["extra_sounds"].stringValue ?? "[]"
        let data = Data(json.utf8)
        return try JSONDecoder().decode([RemoteSoundMeta].self, from: data)
    }

    // MARK: - İndirme

    /// Belirtilen ses dosyasını Storage'dan indirir, Documents'a yazar ve
    /// lokal URL'yi döner. Daha önce indirilmişse yeniden indirmez.
    func download(sound: RemoteSoundMeta) async throws -> URL {
        let dest = localURL(for: sound)
        if FileManager.default.fileExists(atPath: dest.path) {
            return dest
        }
        let ref = storage.reference(withPath: sound.storagePath)
        let data = try await ref.data(maxSize: 10 * 1024 * 1024) // 10 MB üst sınır
        try data.write(to: dest)
        AnalyticsService.logSoundDownloaded(soundId: sound.id)
        return dest
    }

    // MARK: - Yardımcılar

    private func localURL(for sound: RemoteSoundMeta) -> URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("RemoteSounds")
            .appendingPathComponent("\(sound.id).caf")
    }
}

// MARK: - Model

struct RemoteSoundMeta: Codable, Identifiable {
    let id: String
    let nameKey: String
    let storagePath: String

    enum CodingKeys: String, CodingKey {
        case id
        case nameKey = "name_key"
        case storagePath = "path"
    }
}
