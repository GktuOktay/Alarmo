# Görsel Kullanım Kılavuzu

Alarmo'nun her ekranı, gerçek uygulamadan alınmış görüntülerle. Metin
anlatım için [`KULLANIM.md`](../KULLANIM.md); burası "hangi düğme nerede"
sorusunun cevabı.

Görüntüler iPhone 17 Pro Max simülatöründe, örnek içerikle çekildi.

## İçindekiler

- [İlk açılış](#i̇lk-açılış)
- [Dört sekme](#dört-sekme)
- [Alarm oluşturma ve düzenleme](#alarm-oluşturma-ve-düzenleme)
- [Erteleme](#erteleme)
- [Ses ve ses düzeyi](#ses-ve-ses-düzeyi)
- [Tekrar günleri](#tekrar-günleri)
- [Haftalık uyku programı](#haftalık-uyku-programı)
- [Alarm grupları](#alarm-grupları)
- [Alarm çaldığında](#alarm-çaldığında)
- [Widget'lar](#widgetlar)
- [Koyu görünüm](#koyu-görünüm)
- [Apple Watch](#apple-watch)
- [Ayarlar ve izinler](#ayarlar-ve-izinler)

---

## İlk açılış

Uygulama ilk açıldığında üç sayfalık bir tanıtım gelir. Aynı ekranda iOS'un
bildirim izni sorusu da çıkar: alarmın kilit ekranında tam ekran çalabilmesi
ve odak modlarını geçebilmesi buna bağlı.

| Alarmların, gruplu | Tek dokunuşla kapat | İhtiyacın olmayan günleri atla |
|---|---|---|
| ![Tanıtım 1](screenshots/iphone/21-onboarding-1.png) | ![Tanıtım 2](screenshots/iphone/22-onboarding-2.png) | ![Tanıtım 3](screenshots/iphone/23-onboarding-3.png) |

Sağ üstteki **Atla** ile geçebilirsin. Sonradan görmek istersen
**Ayarlar → Hakkında → Tanıtımı tekrar göster**.

## Dört sekme

Alt çubukta dört sekme var: **Takvim**, **Alarmlar**, **Alarm Grupları**,
**Ayarlar**.

| Takvim | Alarmlar |
|---|---|
| ![Takvim](screenshots/iphone/01-takvim.png) | ![Alarmlar](screenshots/iphone/02-alarmlar.png) |

**Takvim** — Noktalı günler o gün alarm olduğunu gösterir. Bir güne
dokununca altta o günün alarmları ve durumları listelenir (*Bekliyor*,
*Atlandı*, *Kapatıldı*). İleri tarihli bir günü buradan atlayabilirsin.

**Alarmlar** — En üstte **Haftalık Uyku Programı** kısayolu, altında tüm
alarmlar saate göre sıralı. Her satırda saat, ad, tekrar günleri ve varsa
grup adı görünür; sağdaki anahtar alarmı açıp kapatır. Sağ üstteki **+**
yeni alarm oluşturur.

## Alarm oluşturma ve düzenleme

| Yeni alarm | Alarm detayı |
|---|---|
| ![Yeni alarm](screenshots/iphone/13-yeni-alarm.png) | ![Alarm detayı](screenshots/iphone/03-alarm-detay.png) |

Yeni alarmda saati çarkla seçer, ad verirsin. Alt satırların her biri kendi
ekranını açar: **Tekrar**, **Ertele**, **Uyku / uyanma alarmı**, **Grup**,
**Ses**. **Vazgeç** ve **Kaydet** üsttedir.

Var olan bir alarma dokunduğunda detay ekranı açılır; oradan ayrıca **Bitiş
tarihi** ve **Ses düzeyi** ayarlanır. **Uyku / uyanma alarmı** açıkken alarm
Haftalık Uyku Programı kartında da yer alır.

**Grup** satırı mevcut grupları listeler; **Yeni grup…** ile aynı yerden yeni
bir grup açabilirsin — önce Alarm Grupları sekmesine gitmen gerekmez.

![Grup seçici](screenshots/iphone/24-grup-secici.png)

## Erteleme

Erteleme iki yerden ayarlanır ve ikisi de aynı değeri yazar.

| Oluşturma akışında Ertele ekranı | Detaydaki süre listesi |
|---|---|
| ![Ertele ekranı](screenshots/iphone/14-ertele-secim.png) | ![Erteleme süresi](screenshots/iphone/04-erteleme.png) |

- **Ertele** anahtarı kapalıysa çalma ekranında Ertele düğmesi çıkmaz.
- **Erteleme süresi** dakika listesinden seçilir; varsayılan **9 dakika**.
- Ertelenen alarm, seçilen süre kadar sonra yeniden çalar; o günün grup
  iptali bu yeni zamanı da kapsar.

## Ses ve ses düzeyi

| Ses ekranı | Ses listesi |
|---|---|
| ![Ses](screenshots/iphone/05-ses.png) | ![Ses seçimi](screenshots/iphone/05b-ses-secimi.png) |

Uygulamayla gelen tonlar listeden seçilir (Nazik Uyanış, Klasik Acil Alarm,
Çan Sesi, Yükselen Ton…). Alttaki kaydırıcı o alarmın ses düzeyini tutar.
Ekrandaki not, Critical Alert yetkisi olmadan ses düzeyinin sistem sesine
bağlı kalabileceğini söyler — sessize alınmış bir telefonda beklentiyi doğru
kurmak için.

## Tekrar günleri

![Tekrar](screenshots/iphone/06-tekrar.png)

**Tekrar** kapalıyken alarm bir kez çalar ve biter. Açıkken seçtiğin günler
vurgulanır; alarm yalnızca o günlerde çalar.

## Haftalık uyku programı

![Haftalık uyku programı](screenshots/iphone/07-uyku-programi.png)

Haftanın yedi günü için ayrı **Uyku** ve **Uyanma** saati. Her satırın kendi
anahtarı var: kapalıyken o gün için sessiz, bilgi amaçlı bir bildirim gelir —
alarm çalmaz. Bu tablo normal alarm listesinden bağımsızdır.

## Alarm grupları

| Grup listesi | Grup detayı |
|---|---|
| ![Gruplar](screenshots/iphone/08-gruplar.png) | ![Grup detayı](screenshots/iphone/09-grup-detay.png) |

Grup, aynı sabaha ait alarmları tek bir şey gibi yönetmeni sağlar. Detay
ekranında:

- **Durum** ve **Alarm sayısı** — grubun özeti.
- **Mevcut alarm ekle / Yeni alarm oluştur** — gruba alarm katmanın iki yolu.
- **Gün atla** — başlangıç ve bitiş tarihi seçip **Bu grubu atla**'ya
  dokunursan, o aralıkta grubun hiçbir alarmı çalmaz. Tatil planı buradan
  kurulur.
- **Alarmlar** — gruptaki alarmlar; dokununca kendi detayına gider.

## Alarm çaldığında

| Çalma ekranı | Daha fazla |
|---|---|
| ![Çalma](screenshots/iphone/15-calma.png) | ![Grup sustur](screenshots/iphone/16-grup-sustur.png) |

Çalma ekranında üç seçenek var:

- **Alarmı kapat** — yalnızca çalan alarmı durdurur.
- **Ertele** — alarmın erteleme süresi kadar sonra yeniden çalar.
- **Daha fazla** — toplu iptal seçeneklerini açar:
  - **Bu grubun bugünkü alarmlarını kapat** — aynı gruptaki kalan alarmlar
    bugünlük iptal olur; yarın hepsi yerli yerinde.
  - **3 saat içindeki alarmları kapat** — gruptan bağımsız, yakın zamanlı
    alarmları susturur.
  - **Bugünkü tüm alarmları kapat** — günün geri kalanını temizler.

İptal her zaman **yalnızca bugün** içindir. Alarmın kendisi silinmez, kapanmaz.

## Widget'lar

Ana ekrana uzun bas → **+** → **Alarmo** ile üç widget'tan birini eklersin.

| Sonraki alarm (küçük) | Grup şeridi (orta) | Alarm listesi (büyük) |
|---|---|---|
| ![Sonraki alarm](screenshots/iphone/17-widget-galeri.png) | ![Grup şeridi](screenshots/iphone/18-widget-2.png) | ![Alarm listesi](screenshots/iphone/19-widget-3.png) |

- **Sonraki alarm** — sıradaki alarmın saati, grubu ve o gün kalan alarm
  sayısı.
- **Grup şeridi** — grubun sonraki alarmı, yanında o günün kalan saatleri ve
  "sonra sessiz" satırı.
- **Alarm listesi** — bugün kalan tüm alarmlar, gruplarıyla.

Ana ekranda gerçek veriyle:

![Ana ekranda widget'lar](screenshots/iphone/20-widget-home.png)

Widget verisi App Group üzerinden paylaşılan bir günlük özetten okunur;
widget uzantısı SwiftData deposuna hiç dokunmaz. Widget'a dokunmak
uygulamanın ilgili ekranını açar.

Bir alarm çaldıktan sonra küçük widget yerini **Uyandım** düğmesine bırakır:
dokunduğunda uygulama açılır ve o grubun kalan alarmları susar — çalan alarmı
bilekten kapatmakla aynı sonuç.

## Koyu görünüm

Bütün ekranlar koyu görünümü destekler. **Ayarlar → Görünüm**'den sistemi
izleyebilir ya da elle seçebilirsin.

| Görünüm ayarı | Alarmlar | Takvim | Grup detayı |
|---|---|---|---|
| ![Görünüm](screenshots/iphone/26-gorunum.png) | ![Koyu alarmlar](screenshots/iphone/27-koyu-alarmlar.png) | ![Koyu takvim](screenshots/iphone/28-koyu-takvim.png) | ![Koyu grup](screenshots/iphone/29-koyu-grup-detay.png) |

## Apple Watch

| Çalma | Grup sustur | Bileğinde |
|---|---|---|
| ![Watch çalma](screenshots/watch/01-calma.png) | ![Watch grup sustur](screenshots/watch/02-grup-sustur.png) | ![Watch bilek](screenshots/watch/03-bilek.png) |

Watch uygulaması telefondan bağımsız çalışır. Alarmı bilekten kapatır,
erteler veya grubun tamamını susturursun. HealthKit izni verildiyse ve
**Otomatik uyanma sorusu** açıksa, uyanma penceresinde Watch "uyandın mı?"
diye sorar — sen onaylamadan hiçbir alarm kapanmaz.

## Ayarlar ve izinler

| Ayarlar | İzinler | Kullanım kılavuzu |
|---|---|---|
| ![Ayarlar](screenshots/iphone/10-ayarlar.png) | ![İzinler](screenshots/iphone/11-izinler.png) | ![Kılavuz](screenshots/iphone/12-kilavuz.png) |

- **Dil / Görünüm** — sistemi izle ya da elle seç.
- **Otomatik uyanma sorusu** — HealthKit tabanlı uyanma tahmini; kapalıyken
  Watch soru sormaz.
- **Takvim önerileri** — sistem takvimindeki izin/tatil günleri için atlama
  önerisi. Varsayılan **kapalı**.
- **İzinler** — bildirim, Sağlık ve Takvim izinlerinin sistemden okunan
  durumu; bir satıra dokunmak sistem Ayarlar'ına götürür.
- **Kullanım Kılavuzu** — [`KULLANIM.md`](../KULLANIM.md) uygulama içinde
  açılır.
- **Hakkında** — sürüm numarası, sürüm notları ve **Tanıtımı tekrar göster**.

Sürüm numarasına dokunmak sürüm notlarını açar; her sürümde neyin değiştiği
son kullanıcı diliyle yazılıdır.

![Sürüm notları](screenshots/iphone/25-surum-notlari.png)
