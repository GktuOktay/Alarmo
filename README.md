<div align="center">

# AlarmApp

### Alarmlarını grupla. Uyandığında bileğine bir kez dokun, sabahın geri kalanı sussun.

iPhone ve Apple Watch için, verini cihazdan çıkarmayan bir alarm uygulaması

[![CI](https://github.com/GktuOktay/AlarmApp/actions/workflows/ci.yml/badge.svg)](https://github.com/GktuOktay/AlarmApp/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-iOS%2017%2B%20%7C%20watchOS%2010%2B-lightgrey)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![Sürüm](https://img.shields.io/badge/s%C3%BCr%C3%BCm-1.0.0-blue)

**Türkçe** · [English](README.en.md)

</div>

---

## Tanıdık geldi mi?

Sabaha tek alarm kuran pek yok. Çoğumuz beş tane kuruyoruz: 06:40, 06:55, 07:10… Biri tutmazsa öteki uyandırsın diye.

Sonra gerçekten uyanıyorsun. Ve yarı uykuyla, teker teker hepsini kapatmaya çalışıyorsun. Birini atlarsan on beş dakika sonra yeniden çalıyor — bu sefer duşta ya da yolda.

AlarmApp bu alarmları tek bir grupta toplar. Uyandığında bileğinden bir kez onaylarsın, o sabahın kalan alarmları kendiliğinden susar. Telefonu eline almana bile gerek yok.

## Ekran görüntüleri

| Takvim | Alarmlar | Grup detayı | Ayarlar |
|---|---|---|---|
| ![Takvim](docs/screenshots/01-takvim.png) | ![Alarmlar](docs/screenshots/02-alarmlar.png) | ![Grup detayı](docs/screenshots/03-gruplar.png) | ![Ayarlar](docs/screenshots/04-ayarlar.png) |

## Neler yapıyor?

**Bir dokunuş, bütün sabah.** Alarmlarını gruplarsın. Biri çaldığında "Grup — bugün" dersin, o gruptaki kalan alarmlar iptal olur. Sadece bugün için; yarın sabah her şey yerli yerinde.

**Tatilde alarm kurcalamak yok.** Pazartesi tatile çıkıyorsan, o günleri takvimden önceden işaretlersin. Sabahları tek tek kapatmakla uğraşmazsın.

**Takvimin zaten biliyor.** İstersen sistem takvimindeki izin ve tatil günlerini okuyup "bu günü atlayalım mı?" diye sorar. Bu özellik varsayılan olarak kapalı ve okuduğu hiçbir şey cihazdan çıkmıyor.

**Telefon başka odada olsa bile.** Watch uygulaması kendi başına çalışır. Alarmı bilekten kapatır, erteler ya da grubun tamamını susturursun.

**Sensörler karar vermez, sen verirsin.** HealthKit'e izin verirsen ve uyanma penceresindeysen, Watch "uyandın mı?" diye sorar. Sen onaylamadan hiçbir alarm kapanmaz.

**Kilit ekranında gerçek bir alarm.** iOS 26'da AlarmKit sayesinde tam ekran çalar, odak modlarını geçer. Daha eski sürümlerde yerel bildirime düşer.

**Herkes için okunur.** Dynamic Type, VoiceOver ve Azaltılmış Hareket baştan desteklenir. Arayüz yedi dilde: Türkçe, İngilizce, Fransızca, İspanyolca, Rusça, Çince ve Arapça.

Ayrıntılı anlatım için: [`KULLANIM.md`](KULLANIM.md)

## Üç kural

Bu üç madde, tartışmalı bir karar çıktığında neye göre karar verdiğimizi anlatır.

| Kural | Ne demek |
|---|---|
| **Önce cihaz** | Verin sende kalır. Bulut senkronu yok, hesap yok, analitik SDK'sı yok. |
| **Sessizce susmaz** | Bir alarm asla sessizce iptal edilmez. Bir işlem hata verirse alarm yine de çalar. |
| **Açık onay** | Uyanma tespiti tek başına alarmı kapatmaz. Son sözü kullanıcı söyler. |

---

## Geliştirme

**Gerekenler**

- **Xcode 26 veya üzeri** — AlarmKit iOS 26 SDK'sı ile geliyor
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`) — proje dosyası `project.yml`'den üretiliyor
- **iPhone 11 ve sonrası** (iOS 17+) / watchOS 10+
- Cihazda çalıştırmak ve TestFlight için Apple Developer hesabı

> Minimum iOS 17 sınırı SwiftData'dan geliyor. iPhone 11 bu sürümü çalıştırıyor; daha eskiler desteklenmiyor.

```bash
git clone https://github.com/GktuOktay/AlarmApp.git
cd AlarmApp
./scripts/generate-xcode.sh
open AlarmApp.xcodeproj
```

Scheme olarak **AlarmApp-iOS**'u seç; Watch uygulaması onunla birlikte derlenip gömülüyor.

### Testler

```bash
# Çekirdek paket — 83 test, simülatör gerekmez
cd AlarmAppCore && swift test

# Uygulama katmanı — 9 test, simülatör gerekir
xcodebuild test -project AlarmApp.xcodeproj -scheme AlarmApp-iOS \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# Lint
swiftlint lint --strict
```

CI her push ve PR'da üçünü de çalıştırıyor, ayrıca `project.pbxproj` ile `project.yml`'nin uyumlu kaldığını denetliyor.

### Mimari

```
AlarmAppCore/        Swift Package — SwiftUI içermez
  Domain/            Saf iş kuralları (erteleme, toplu iptal, uyanma tespiti, tekrar açılımı)
  Data/              SwiftData deposu, bildirim planlama
  Connectivity/      WatchConnectivity sözleşmeleri ve senkron uygulayıcı
AlarmApp-iOS/        iPhone arayüzü (SwiftUI) + AlarmActions kullanım katmanı
AlarmApp-Watch/      Apple Watch arayüzü (SwiftUI) + WatchAlarmActions
AlarmApp-iOSTests/   Uygulama katmanı testleri
```

Üç şeye dikkat ediyoruz:

- `AlarmAppCore` hiçbir yerde SwiftUI'ı import etmiyor. Bu sayede iş kurallarını simülatör açmadan test edebiliyoruz.
- Depo sınırından `@Model` nesnesi geçmiyor; yalnızca `Sendable` değer tipleri geçiyor. Actor izolasyonu böyle güvende kalıyor.
- Kapat, ertele ve toplu iptal akışları tek bir katmanda (`AlarmActions`) toplanıyor. Ekranlarda iş mantığı yok.

Ayrıntılar: [`docs/02-teknik-mimari.md`](docs/02-teknik-mimari.md)

### Dokümanlar

| Dosya | İçerik |
|---|---|
| [`docs/00-PRD-…`](docs/00-PRD-urun-gereksinim-dokumani.md) | Ürün gereksinimleri |
| [`docs/01-ux-…`](docs/01-ux-tasarim-ve-akislar.md) | UX ve akışlar |
| [`docs/02-teknik-…`](docs/02-teknik-mimari.md) | Teknik mimari |
| [`docs/03-veri-…`](docs/03-veri-modeli-ve-arayuzler.md) | Veri modeli |
| [`docs/04-yol-…`](docs/04-yol-haritasi-ve-sprintler.md) | Yol haritası |
| [`docs/05-test-…`](docs/05-test-qa-plani.md) | Test planı |
| [`docs/06-acik-…`](docs/06-acik-kaynak-governance.md) | Açık kaynak yönetimi |
| [`docs/07-detayli-…`](docs/07-detayli-ekran-ve-fonksiyon-spesifikasyonu.md) | Ekran spesifikasyonu |
| [`docs/09-referans-…`](docs/09-referans-kaynaklar.md) | Referans kaynaklar |

## Katkı

Katkıya açığız — **Türkçe de İngilizce de yazabilirsin**.

Nereden başlayacağını [`CONTRIBUTING.md`](CONTRIBUTING.md) anlatıyor: hangi kodun nereye yazıldığı, hangi komutların geçmesi gerektiği ve projenin değişmez kuralları orada. Hata bildirimi ya da özellik isteği için issue şablonlarını kullan. Büyük bir değişiklik düşünüyorsan, kod yazmadan önce bir issue açıp konuşalım.

## Topluluk ve güvenlik

- Davranış kuralları: [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)
- Güvenlik açığı buldunsa [`SECURITY.md`](SECURITY.md)'yi oku — **lütfen genel issue açma**
- Sürüm notları (son kullanıcı için, sade Türkçe): [`CHANGELOG.md`](CHANGELOG.md)

## Durum

İlk kararlı sürüm: **1.0.0**. Güncel sürüm her zaman [`VERSION`](VERSION) dosyasında.

## Lisans

[MIT](LICENSE) © 2026 Göktuğ Oktay
