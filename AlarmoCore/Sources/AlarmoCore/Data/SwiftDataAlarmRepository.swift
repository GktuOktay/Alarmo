import Foundation
import SwiftData

/// SwiftData destekli `AlarmRepository`.
///
/// Depo yüzeyi geniş olduğu için konusuna göre ayrı dosyalara bölündü; hepsi
/// aynı actor'ün uzantısı, yani izolasyon tek noktada kalıyor:
///
/// - `+Alarms`  — alarm/grup yaşam döngüsü ve haftalık program
/// - `+Actions` — kapatma, erteleme, toplu iptal, uyanma olayı
/// - `+Bypass`  — gün atlama ve istisnalar
/// - `+Queries` — okuma tarafı ve ileri tarihli materyalizasyon
///
/// Burada yalnızca birden fazla dosyanın paylaştığı düşük seviyeli yardımcılar var.

public enum SwiftDataAlarmRepositoryError: Error, Sendable, Equatable {
    case groupNotFound
    case alarmNotFound
    case instanceNotFound
    case snoozeDisabled
}

@ModelActor
public actor SwiftDataAlarmRepository: AlarmRepository {
    /// Dosyalar arası kullanıldığı için `private` değil; modül dışına açık değil.
    func cancel(
        instances: [AlarmInstance],
        reason: CancelReason = .manualToday,
        at now: Date = Date()
    ) throws -> [UUID] {
        var cancelledIds: [UUID] = []
        for instance in instances {
            instance.status = .cancelled
            instance.cancelledReason = reason
            instance.updatedAt = now
            cancelledIds.append(instance.id)
        }
        try modelContext.save()
        return cancelledIds
    }

    /// Dosyalar arası kullanıldığı için `private` değil; modül dışına açık değil.
    func fetchGroup(id: UUID) throws -> AlarmGroup? {
        try modelContext.fetch(FetchDescriptor<AlarmGroup>()).first { $0.id == id }
    }

    private func fetchAlarm(id: UUID) throws -> Alarm? {
        try modelContext.fetch(FetchDescriptor<Alarm>()).first { $0.id == id }
    }

    /// Dosyalar arası kullanıldığı için `private` değil; modül dışına açık değil.
    func requireGroup(id: UUID) throws -> AlarmGroup {
        guard let group = try fetchGroup(id: id) else {
            throw SwiftDataAlarmRepositoryError.groupNotFound
        }
        return group
    }

    /// Dosyalar arası kullanıldığı için `private` değil; modül dışına açık değil.
    func requireAlarm(id: UUID) throws -> Alarm {
        guard let alarm = try fetchAlarm(id: id) else {
            throw SwiftDataAlarmRepositoryError.alarmNotFound
        }
        return alarm
    }
}
