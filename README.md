<div align="center">

# Alarmo

### Alarmlarını grupla. Uyandığında bileğine bir kez dokun, sabahın geri kalanı sussun.

iPhone ve Apple Watch için, verini cihazdan çıkarmayan bir alarm uygulaması

[![CI](https://github.com/GktuOktay/Alarmo-dev/actions/workflows/ci.yml/badge.svg)](https://github.com/GktuOktay/Alarmo-dev/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-iOS%2017%2B%20%7C%20watchOS%2010%2B-lightgrey)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![Sürüm](https://img.shields.io/badge/s%C3%BCr%C3%BCm-1.0.2-blue)

**Türkçe** · [English](README.en.md)

</div>

---

## Tanıdık geldi mi?

Sabaha tek alarm kuran pek yok. Çoğumuz beş tane kuruyoruz: 06:40, 06:55, 07:10… Biri tutmazsa öteki uyandırsın diye.

Sonra gerçekten uyanıyorsun. Ve yarı uykuyla, teker teker hepsini kapatmaya çalışıyorsun. Birini atlarsan on beş dakika sonra yeniden çalıyor — bu sefer duşta ya da yolda.

Alarmo bu alarmları tek bir grupta toplar. Uyandığında bileğinden bir kez onaylarsın, o sabahın kalan alarmları kendiliğinden susar. Telefonu eline almana bile gerek yok.

## Ekran görüntüleri

**Günlük kullanım**

| Takvim | Alarmlar | Grup listesi | Grup detayı |
|---|---|---|---|
| ![Takvim](docs/screenshots/iphone/01-takvim.png) | ![Alarmlar](docs/screenshots/iphone/02-alarmlar.png) | ![Gruplar](docs/screenshots/iphone/08-gruplar.png) | ![Grup detayı](docs/screenshots/iphone/09-grup-detay.png) |

**Alarm çaldığında**

| Çalma ekranı | Toplu iptal | Erteleme süresi | Alarm detayı |
|---|---|---|---|
| ![Çalma](docs/screenshots/iphone/15-calma.png) | ![Grup sustur](docs/screenshots/iphone/16-grup-sustur.png) | ![Erteleme](docs/screenshots/iphone/04-erteleme.png) | ![Alarm detayı](docs/screenshots/iphone/03-alarm-detay.png) |

**Alarm kurma**

| Yeni alarm | Tekrar günleri | Ses seçimi | Haftalık uyku programı |
|---|---|---|---|
| ![Yeni alarm](docs/screenshots/iphone/13-yeni-alarm.png) | ![Tekrar](docs/screenshots/iphone/06-tekrar.png) | ![Ses](docs/screenshots/iphone/05b-ses-secimi.png) | ![Uyku programı](docs/screenshots/iphone/07-uyku-programi.png) |

**Widget'lar**

| Sonraki alarm | Grup şeridi | Alarm listesi | Ana ekranda |
|---|---|---|---|
| ![Sonraki alarm](docs/screenshots/iphone/17-widget-galeri.png) | ![Grup şeridi](docs/screenshots/iphone/18-widget-2.png) | ![Alarm listesi](docs/screenshots/iphone/19-widget-3.png) | ![Ana ekran](docs/screenshots/iphone/20-widget-home.png) |

**Koyu görünüm**

| Alarmlar | Takvim | Grup detayı | Görünüm ayarı |
|---|---|---|---|
| ![Koyu alarmlar](docs/screenshots/iphone/27-koyu-alarmlar.png) | ![Koyu takvim](docs/screenshots/iphone/28-koyu-takvim.png) | ![Koyu grup](docs/screenshots/iphone/29-koyu-grup-detay.png) | ![Görünüm](docs/screenshots/iphone/26-gorunum.png) |

**Ayarlar, izinler, ilk açılış**

| Ayarlar | İzinler | Sürüm notları | Tanıtım |
|---|---|---|---|
| ![Ayarlar](docs/screenshots/iphone/10-ayarlar.png) | ![İzinler](docs/screenshots/iphone/11-izinler.png) | ![Sürüm notları](docs/screenshots/iphone/25-surum-notlari.png) | ![Tanıtım](docs/screenshots/iphone/22-onboarding-2.png) |

**Apple Watch**

| Çalma | Grup sustur | Bilekte |
|---|---|---|
| ![Watch çalma](docs/screenshots/watch/01-calma.png) | ![Watch grup sustur](docs/screenshots/watch/02-grup-sustur.png) | ![Watch bilek](docs/screenshots/watch/03-bilek.png) |

**Bütün ekranlar, açıklamalarıyla: [`docs/gorsel-kilavuz.md`](docs/gorsel-kilavuz.md)**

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
git clone https://github.com/GktuOktay/Alarmo-dev.git
cd Alarmo-dev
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
