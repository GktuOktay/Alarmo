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

    /// Where the store has always lived: `Application Support/default.store` in
    /// the app's own container.
    ///
    /// This has to be spelled out. A bare `ModelConfiguration()` resolves to the
    /// App Group container as soon as the target declares an app-group
    /// entitlement — which the widget work added — and every existing user's
    /// alarms would silently disappear behind a fresh, empty store on upgrade.
    /// The app group carries the widget snapshot; it must not carry the store.
    public static func defaultStoreURL() throws -> URL {
        let directory = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        return directory.appendingPathComponent("default.store")
    }

    public static func makeOnDisk(url: URL? = nil) throws -> ModelContainer {
        let configuration = ModelConfiguration(url: try url ?? defaultStoreURL())
        do {
            return try ModelContainer(
                for: schema(), migrationPlan: AlarmoMigrationPlan.self, configurations: [configuration]
            )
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
                return try ModelContainer(
                    for: schema(), migrationPlan: AlarmoMigrationPlan.self, configurations: [configuration]
                )
            } catch {
                AppLog.error(.swiftdata, "makeOnDisk recovery open failed", error: error)
                throw error
            }
        }
    }

    // CloudKit sync destekli container. iCloud capability ve entitlement aktif olduğunda kullanılır.
    // swiftlint:disable:next line_length
    public static func makeCloudKit(containerIdentifier: String = "iCloud.com.gktuoktay.AlarmApp") throws -> ModelContainer {
        let storeURL = try defaultStoreURL()
        let configuration = ModelConfiguration(
            url: storeURL,
            cloudKitDatabase: .private(containerIdentifier)
        )
        return try ModelContainer(
            for: schema(), migrationPlan: AlarmoMigrationPlan.self, configurations: [configuration]
        )
    }
}
