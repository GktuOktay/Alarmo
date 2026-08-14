# Kullanım Kılavuzu

Alarmo'yu günlük hayatta nasıl kullanacağını anlatan kısa bir rehber. Her ekranın görüntüsüyle anlatıldığı sürüm: [`docs/gorsel-kilavuz.md`](docs/gorsel-kilavuz.md). Geliştirici/mimari dokümanlar için [`docs/`](docs/) klasörüne bakabilirsin.

## İlk açılış

Uygulamayı ilk açtığında 3 sayfalık kısa bir tanıtım (onboarding) karşına çıkar:

1. **Alarmlarını grupla** — Birden fazla alarmı bir grupta toplayabilirsin.
2. **Tek dokunuşla iptal et** — Gruptaki bir alarmı kapattığında, o günkü kalan alarmlar otomatik iptal edilir.
3. **Tatil günlerini önceden planla** — Takvim'den ileri tarihli günler için alarmları atlayabilirsin.

Bu ekranı "Atla" ile geçebilirsin. Sonradan tekrar görmek istersen **Ayarlar → Hakkında → Tanıtımı tekrar göster**'e dokunman yeterli; uygulamayı silmene gerek yok.

## Haftalık uyku programı

**Alarmlar** sekmesinin en üstündeki **Haftalık Uyku Programı**, haftanın yedi günü için ayrı ayrı uyku ve uyanma saati tutar:

- Her gün için **Uyku** ve **Uyanma** saatini ayrı ayarlarsın.
- Her satırın kendi **hatırlatıcı anahtarı** vardır. Kapalıyken o gün için sessiz, bilgi amaçlı bir bildirim gelir — alarm çalmaz.
- Bu program normal alarmlardan bağımsızdır ve **Alarmlar** listesindeki "Diğer" bölümünde görünmez.

> Apple Saat uygulamasındaki Uyku Programı otomatik okunmaz; buradaki tablo ayrıdır.

## Alarm oluşturma

1. **Alarmlar** sekmesinde sağ üstteki **+** butonuna dokun.
2. Saat ve isim gir.
3. Aşağıdaki satırlara dokunarak ayrıntıları düzenle — her biri kendi ekranına açılır (Apple Saat uygulamasındaki gibi):
   - **Tekrar** — hangi günler çalınsın
   - **Bitiş tarihi** — alarmın ne zamana kadar geçerli olacağı
   - **Erteleme** — erteleme süresi
   - **Uyanma programı** — otomatik uyanma algılamasıyla ilişkilendirme
   - **Grup** — bu alarmı bir gruba ekle
   - **Ses** — alarm sesi ve önizleme
4. Aynı gün/saat aralığında çakışan bir alarm varsa üstte uyarı belirir (kaydetmeden önce görürsün).

## Alarm grupları — uygulamanın kalbi

Gruplar isteğe bağlıdır ama asıl fark yaratan özellik burada:

- **Alarm Grupları** sekmesinden yeni bir grup oluştur (ör. "İş Günü Sabahı").
- Bir gruba istediğin kadar alarm ekle — mesela 06:00, 06:10, 06:20, 06:30 gibi art arda alarmlar.
- Sabah alarmlardan biri çaldığında ekranda üç seçenek görürsün:
  - **Kapat** — sadece o alarmı durdur
  - **Ertele** — birkaç dakika sonra tekrar çalsın
  - **Daha fazla** → **Grup — bugün** — o gruptaki **bugüne ait tüm kalan alarmları** tek dokunuşla iptal et

Bu sayede "art arda kurduğun alarmlardan biri çaldığında hepsini tek tek kapatma" derdi ortadan kalkar.

Bir grubun tamamını ileri tarihli günler için de atlayabilirsin: **Alarm Grupları → grup → Gün atla** bölümünden başlangıç ve bitiş tarihi seçip **Bu grubu atla**'ya dokun.

## Takvim ve tatil günleri

**Takvim** sekmesinde:

- Bir güne dokunarak o günün alarm/grup durumunu görürsün.
- Sağa/sola kaydırarak ay değiştirebilirsin.
- Bir alarmı veya grubu ileri tarihli bir gün için **atla (bypass)** olarak işaretleyebilirsin — böylece o gün için hiç alarm çalmaz, her sabah elle kapatmana gerek kalmaz (örn. tatile çıkarken).
- **Ayarlar → Takvimden atlama önerileri**'ni açarsan, uygulama sistem takvimindeki (izin/tatil gibi) günleri tespit edip sana atlama önerisi sunar. Bu özellik **opt-in**'dir ve veriler cihazdan dışarı çıkmaz.

## Widget'lar

Ana ekrana uzun basıp **+ → Alarmo** ile üç widget'tan birini ekleyebilirsin:

- **Sonraki alarm** (küçük) — sıradaki alarmın saati, grubu ve o gün kalan alarm sayısı.
- **Grup şeridi** (orta) — grubun sonraki alarmı, yanında günün kalan saatleri.
- **Alarm listesi** (büyük) — bugün kalan tüm alarmlar, gruplarıyla.

Widget'a dokunmak uygulamanın ilgili ekranını açar. Widget yalnızca cihazda tutulan günlük bir özeti okur; dışarıya hiçbir şey gitmez.

## Apple Watch

- Watch uygulaması telefonla bağımsız çalışabilir (`WKRunsIndependentlyOfCompanionApp`).
- Alarm çaldığında bilekten **Kapat / Ertele / Daha fazla** aynı şekilde kullanılabilir.
- HealthKit izni verilirse ve **Otomatik uyanma sorusu** açıksa, sensörler uyanmış olabileceğini düşünürse Watch sana "Uyandın mı?" diye sorar; onaylamadan alarm kapanmaz.

## Ayarlar

- **Dil / Görünüm** — sistem varsayılanını kullan ya da elle seç.
- **Otomatik uyanma sorusu** — HealthKit tabanlı uyanma tahmini (isteğe bağlı, izin gerektirir).
- **Takvimden atlama önerileri** — yukarıda anlatılan opt-in özellik.
- **İzinler** — bildirim, HealthKit ve Takvim izinlerinin durumunu tek ekranda gösterir.
- **Bildirimler → Durum** — bildirim izninin güncel durumu; reddedilmişse doğrudan sistem Ayarlar'ına yönlendirir.
- **Kullanım Kılavuzu** — bu belgeyi uygulama içinde açar.
- **Hakkında** — sürüm numarasına dokununca sürüm notlarını açar; ayrıca build numarası ve **Tanıtımı tekrar göster** düğmesi burada.

## Gizlilik

Alarmo **local-first**'tür: hiçbir veri bir sunucuya gönderilmez, hesap oluşturman gerekmez. HealthKit ve Takvim verileri yalnızca cihazda işlenir. Ayrıntı için [`SECURITY.md`](SECURITY.md#gizlilik-notu).
