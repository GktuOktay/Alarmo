import Foundation
import SwiftData

public enum ModelContainerFactory {
    public static func schema() -> Schema {
        Schema([
            AlarmGroup.self,
            Alarm.self,
            AlarmInstance.self,
            AlarmException.self,
            WakeEventLog.self
        ])
    }

    public static func makeInMemory() throws -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema(), configurations: [configuration])
    }

    /// Non-throwing in-memory container for SwiftUI `#Preview` blocks, so previews don't
    /// each need their own `try!`. Only the schema can make this fail, which would break
    /// every preview anyway — so trapping here, once, is the honest behaviour.
    /// Never call this from shipping code paths; use `makeInMemory()` or `makeOnDisk()`.
    public static func makePreview() -> ModelContainer {
        do {
            return try makeInMemory()
        } catch {
            preconditionFailure("Önizleme container'ı oluşturulamadı: \(error)")
        }
    }

    public static func makeOnDisk(url: URL? = nil) throws -> ModelContainer {
        let configuration: ModelConfiguration
        if let url {
            configuration = ModelConfiguration(url: url)
        } else {
            configuration = ModelConfiguration()
        }
        do {
            return try ModelContainer(for: schema(), configurations: [configuration])
        } catch {
            AppLog.error(.swiftdata, "makeOnDisk open failed; wiping incompatible store", error: error)
            // 0.0.x: wipe incompatible store after schema breaks (e.g. new AlarmException.alarmId).
            let storeURL = configuration.url
            let fm = FileManager.default
            for suffix in ["", "-wal", "-shm"] {
                let file = URL(fileURLWithPath: storeURL.path + suffix)
                try? fm.removeItem(at: file)
            }
            // Also clear default Application Support folder siblings if named differently
            if let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                if let contents = try? fm.contentsOfDirectory(at: appSupport, includingPropertiesForKeys: nil) {
                    for file in contents where file.lastPathComponent.contains("default")
                        || file.pathExtension == "store"
                        || file.lastPathComponent.contains("SwiftData")
                    {
                        try? fm.removeItem(at: file)
                    }
                }
            }
            do {
                return try ModelContainer(for: schema(), configurations: [configuration])
            } catch {
                AppLog.error(.swiftdata, "makeOnDisk recovery open failed", error: error)
                throw error
            }
        }
    }
}
