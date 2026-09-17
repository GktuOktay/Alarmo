# Ekran kaydı çekim listesi (prova koşusu)

iPhone 17 Pro Simulator'da temiz kurulumla yapılan prova. Buradaki PNG'ler
**Apple'a gönderilmez** — kaydı fiziksel cihazda çekerken hangi ekranın hangi
sırayla geleceğini görmek için.

| # | Dosya | Ekran | Not |
|---|---|---|---|
| 1 | `01-alarmkit-izni.png` | AlarmKit izin uyarısı | Uygulama açılır açılmaz çıkıyor, onboarding'den ÖNCE |
| 2 | `02-saglik-izni.png` | Sağlık (uyku) izin sayfası | Bu da onboarding'den önce, üst üste |
| 3 | `03-onboarding-1.png` | "Alarmların, gruplu" | Tanıtım 1/3 |
| 4 | `04-onboarding-2.png` | "Tek dokunuşla kapat" | Tanıtım 2/3 |
| 5 | `05-onboarding-3.png` | "İhtiyacın olmayan günleri atla" | Tanıtım 3/3, "Başla" |
| 6 | `06-takvim-ana-ekran.png` | Takvim sekmesi | Açılış sekmesi |
| 7 | `07-alarmlar-bos.png` | Alarmlar sekmesi, boş | Sağ üstte + |
| 8 | `08-yeni-alarm.png` | Yeni alarm formu | Tekrar / Ertele / Grup / Ses alanları |
| 9 | `09-alarm-listesi.png` | Alarm kaydedildi | 06:00 |
| 10 | `10-grup-olustur.png` | Grup oluşturuldu | "Sabah — 0 alarm" |
| 11 | `11-grup-detay.png` | Grup detayı | "Mevcut alarm ekle" / "Gün atla" |
| 12 | `12-gruba-alarm-eklendi.png` | Alarm gruba bağlandı | Alarm sayısı 1 |
| 13 | `13-ayarlar.png` | Ayarlar | Otomatik uyanma sorusu, Takvim önerileri |
| 14 | `14-izinler.png` | Ayarlar → İzinler | Üç iznin durumu |

Simulator'da üretilemeyenler — fiziksel cihazda mutlaka çek:

- **Alarmın çalması ve çalma ekranı.** Grup iptalinin gösterildiği tek yer. Apple
  özellikle bunu görmek istiyor.
- **"Grup — bugün" onayı** ve sonrasında kalan alarmın bugün için iptal, yarın
  için duruyor olması.
- **Apple Watch'ta çalma + gruba susturma.** Bilekte, gerçek saatte.
- **Ana ekranda widget.**
- **Uyku verisiyle "Uyandın mı?" sorusu** (Watch'ı takarak uyumak gerekiyor —
  çekilemezse kayıtta atlanabilir, Notes'ta açıklaması var).

---

## Kayıttan önce düzeltilmesi gereken iki şey

Bunlar prova sırasında çıktı. İkisi de Apple'ın ilgilendiği türden.

### 1. İzin uyarıları tanıtımdan önce çıkıyor

Uygulama ilk açılışta hiçbir bağlam vermeden önce AlarmKit, hemen ardından
Sağlık iznini istiyor. Kullanıcı uygulamanın ne olduğunu daha görmedi. Tanıtım
ekranları izinlerden *sonra* geliyor.

Sağlık izninin kaynağı [Alarmo_iOSApp.swift:83](../../Alarmo-iOS/Alarmo_iOSApp.swift#L83):
`autoWakePromptEnabled` varsayılan olarak `true`, bu yüzden ilk açılışta
koşulsuz soruluyor.

Bu, Guideline 5.1.1'in tam olarak baktığı yer: hassas veri izni, kullanıcı o
özelliği istemeden ve neden gerektiğini görmeden isteniyor. Ayrıca App Store
Connect'e yazdığım cevapta "Sağlık izni isteğe bağlı" diyor — uygulamanın
davranışıyla çelişiyor. Kayıtta bu haliyle görünürse ikinci ret riski var.

Yapılması gereken: Sağlık iznini ilk açılıştan çıkar, Ayarlar'daki "Otomatik
uyanma sorusu" anahtarına bağla (Takvim izninde zaten böyle yapılmış —
[SettingsView.swift:156](../../Alarmo-iOS/Views/SettingsView.swift#L156)).
Onboarding'i izinlerden önce göster.

### 2. Ayarlar'da çelişkili durum

`13-ayarlar.png`: "Otomatik uyanma sorusu" anahtarı **açık** görünüyor, hemen
altında "HealthKit izni gerekli. Otomatik uyanma sorusu kullanılamıyor."
yazıyor. Kullanıcı için de incelemeci için de kafa karıştırıcı. İzin yoksa
anahtar kapalı görünmeli.

Bunlar düzeltilmeden kayıt çekilirse, kaydın ilk on saniyesi Apple'a
"bağlamsız sağlık izni" olarak görünecek. Önce bunları düzeltmeni öneririm.
