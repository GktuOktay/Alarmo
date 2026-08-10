<!-- Türkçe veya İngilizce yazabilirsin. You may write in Turkish or English. -->

## Ne değişti? — What changed?

## Neden? — Why?

<!-- İlgili issue varsa bağla: Fixes #123 -->

## Test — Verification

- [ ] `cd AlarmAppCore && swift test` geçti
- [ ] `xcodebuild test -scheme AlarmApp-iOS -destination 'platform=iOS Simulator,name=iPhone 17 Pro'` geçti
- [ ] `swiftlint lint --strict` temiz
- [ ] Davranış değişikliği için test eklendi ya da güncellendi
- [ ] WatchConnectivity / HealthKit içeriyorsa gerçek cihaz notu eklendi (varsa)

## Kullanıcıya görünen değişiklik mi? — User-visible?

- [ ] Evet → `CHANGELOG.md` (ve gerekiyorsa `VERSION`) güncellendi
- [ ] Hayır

## Kontrol listesi — Checklist

- [ ] Commit mesajları `CONTRIBUTING.md`'deki formata uygun
- [ ] `AlarmAppCore` içinde `import SwiftUI` eklenmedi
- [ ] Depo sınırından `@Model` geçirilmedi (yalnızca `Sendable` değer tipleri)
- [ ] Ekranlara iş mantığı eklenmedi; akışlar `AlarmActions` üzerinden
- [ ] Yeni kullanıcı metni varsa 7 dilin tamamına eklendi
- [ ] `project.yml` değiştiyse `xcodegen generate` çalıştırıldı ve `project.pbxproj` commit'lendi
- [ ] Ürün davranışı değiştiyse ilgili `docs/` dosyası aynı PR'da güncellendi

## Fail-safe kontrolü — Fail-safe check

- [ ] Bu değişiklik bir alarmın sessizce iptal olmasına veya çalmamasına yol açamaz
