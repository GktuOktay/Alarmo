# Katkı Rehberi

*[English version below](#contributing-guide)*

AlarmApp'e katkı için teşekkürler. **Türkçe veya İngilizce** yazabilirsin — issue ve PR'larda ikisi de kabul edilir.

## Hızlı başlangıç

```bash
brew install xcodegen swiftlint
git clone https://github.com/GktuOktay/AlarmApp.git
cd AlarmApp
./scripts/generate-xcode.sh
open AlarmApp.xcodeproj
```

**Xcode 26 veya üzeri** gerekir (AlarmKit iOS 26 SDK'sı ile geliyor).

`AlarmApp.xcodeproj` `project.yml`'den üretilir. Hedef, kaynak klasörü veya
derleme ayarı ekliyorsan **`project.yml`'i düzenle**, sonra `xcodegen generate`
çalıştırıp üretilen `project.pbxproj`'u da commit'le. CI ikisinin uyumlu
olduğunu doğrular.

## Değişikliğini doğrula

Aşağıdakiler PR açmadan önce geçmeli — CI de aynılarını çalıştırır:

```bash
cd AlarmAppCore && swift test && cd ..              # çekirdek: 83 test
xcodebuild test -project AlarmApp.xcodeproj -scheme AlarmApp-iOS \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'   # uygulama: 9 test
swiftlint lint --strict
```

## Nereye kod yazılır

| Değişiklik | Yeri |
|---|---|
| İş kuralı (erteleme, tekrar, toplu iptal, uyanma tespiti) | `AlarmAppCore/Sources/AlarmAppCore/Domain/` |
| Kalıcılık, bildirim planlama | `AlarmAppCore/…/Data/` |
| Watch ↔ telefon mesajları | `AlarmAppCore/…/Connectivity/` |
| Kapat / ertele / toplu iptal akışı | `AlarmApp-iOS/AlarmActions.swift`, `AlarmApp-Watch/WatchAlarmActions.swift` |
| Ekranlar | `AlarmApp-iOS/Views/`, `AlarmApp-Watch/Views/` |

## Kod kuralları

- **`AlarmAppCore` içinde `import SwiftUI` yok.** Domain simülatörsüz test edilebilir kalmalı.
- **Depo sınırından `@Model` geçmez** — yalnızca `Sendable` değer tipleri geçer.
- **Ekranlarda iş mantığı olmaz.** Kapat/ertele/iptal akışları `AlarmActions` üzerinden çağrılır; oraya yeni bir adım eklersen her iki platformda da ekle.
- **Fail-safe:** bir alarm asla sessizce iptal edilmemeli. Hata durumunda alarm çalmaya devam etmeli; sessizce yutma.
- Yeni kullanıcıya görünen metin ekliyorsan `Localizable.xcstrings` içine **7 dilin tamamını** ekle (tr, en, fr, es, ru, zh-Hans, ar). Metnin kendisini anahtar olarak kullanma.
- Satır uzunluğu 120 (uyarı) / 200 (hata) — `.swiftlint.yml`.

## Commit mesajları

- **Türkçe**, tutarlı cümleler
- Conventional Commits öneki + Türkçe özet
  Örnek: `özellik: bugün kapat aksiyonunu ana listeye ekle`
- Kullanılan önekler: `özellik:`, `düzeltme:`, `yeniden düzenleme:`, `test:`, `altyapı:`, `doküman:`
- Mesajda **neden**i anlat, sadece **ne** yapıldığını değil
- IDE / yapay zekâ ortak yazar satırı **ekleme**

## Dal stratejisi

- `main` — yayınlanabilir durum
- `feature/*` — kısa ömürlü özellik dalları

## Pull request

1. PR şablonundaki kontrol listesini doldur.
2. WatchConnectivity veya HealthKit içeren değişikliklerde mümkünse **gerçek cihaz notu** ekle — simülatörde WCSession eşleşmez.
3. Kullanıcıya görünen bir değişiklikse `CHANGELOG.md`'yi güncelle (sade Türkçe, son kullanıcıya yönelik) ve gerekiyorsa `VERSION`'ı yükselt.
4. Ürün davranışı değiştiyse ilgili `docs/` dosyasını **aynı PR'da** güncelle.
5. Büyük değişikliklerden önce bir issue açıp tartışman iyi olur.

## Davranış kuralları

Bu projeye katılarak [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) belgesini kabul etmiş olursun.

---

# Contributing Guide

Thanks for your interest in AlarmApp. You can write in **Turkish or English** — both are welcome in issues and pull requests.

## Quick start

```bash
brew install xcodegen swiftlint
git clone https://github.com/GktuOktay/AlarmApp.git
cd AlarmApp
./scripts/generate-xcode.sh
open AlarmApp.xcodeproj
```

**Xcode 26 or newer** is required (AlarmKit ships with the iOS 26 SDK).

`AlarmApp.xcodeproj` is generated from `project.yml`. If you add a target,
source folder, or build setting, **edit `project.yml`**, then run
`xcodegen generate` and commit the regenerated `project.pbxproj`. CI verifies the two stay in sync.

## Verify your change

These must pass before you open a pull request — CI runs the same:

```bash
cd AlarmAppCore && swift test && cd ..              # core: 83 tests
xcodebuild test -project AlarmApp.xcodeproj -scheme AlarmApp-iOS \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'   # app: 9 tests
swiftlint lint --strict
```

## Where code goes

| Change | Location |
|---|---|
| Business rules (snooze, recurrence, bulk cancel, wake detection) | `AlarmAppCore/Sources/AlarmAppCore/Domain/` |
| Persistence, notification scheduling | `AlarmAppCore/…/Data/` |
| Watch ↔ phone messages | `AlarmAppCore/…/Connectivity/` |
| Dismiss / snooze / bulk-cancel flow | `AlarmApp-iOS/AlarmActions.swift`, `AlarmApp-Watch/WatchAlarmActions.swift` |
| Screens | `AlarmApp-iOS/Views/`, `AlarmApp-Watch/Views/` |

## Code conventions

- **No `import SwiftUI` inside `AlarmAppCore`.** The domain must stay testable without a simulator.
- **No `@Model` crosses the repository boundary** — only `Sendable` value types do.
- **No business logic in views.** Dismiss/snooze/cancel go through `AlarmActions`; if you add a step there, add it on both platforms.
- **Fail-safe:** an alarm must never be silently cancelled. On error the alarm keeps ringing — don't swallow failures.
- New user-facing text must be added to `Localizable.xcstrings` in **all 7 languages** (tr, en, fr, es, ru, zh-Hans, ar). Never use the string itself as the key.
- Line length 120 (warning) / 200 (error) — see `.swiftlint.yml`.

## Commit messages

- Written in **Turkish**, in consistent full sentences (this keeps the history uniform — if you're more comfortable in English, write the PR description in English and we'll help with the commit wording)
- Conventional Commits prefix + Turkish summary, e.g. `özellik: bugün kapat aksiyonunu ana listeye ekle`
- Prefixes in use: `özellik:` (feature), `düzeltme:` (fix), `yeniden düzenleme:` (refactor), `test:`, `altyapı:` (chore/infra), `doküman:` (docs)
- Explain **why**, not just what
- **Do not** add IDE or AI co-author trailers

## Branching

- `main` — releasable state
- `feature/*` — short-lived feature branches

## Pull requests

1. Fill in the checklist in the PR template.
2. For WatchConnectivity or HealthKit changes, add a **real-device note** if you can — WCSession does not pair in the simulator.
3. If the change is user-visible, update `CHANGELOG.md` (plain Turkish, written for end users) and bump `VERSION` if needed.
4. If product behavior changes, update the relevant `docs/` file **in the same PR**.
5. For larger changes, open an issue to discuss first.

## Code of conduct

By participating you agree to [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).
