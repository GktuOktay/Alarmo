# Alarmo Gizlilik Politikası

**Yürürlük tarihi:** 10 Ağustos 2026
**Geçerli olduğu ürünler:** Alarmo iPhone uygulaması ve Alarmo Apple Watch uygulaması
**İletişim:** `ggoktugoktay@gmail.com`

## Özet

Alarmo hiçbir kişisel veri toplamaz. Sunucumuz yok, hesap sistemi yok, analitik yok,
reklam yok, üçüncü taraf yazılım geliştirme kiti (SDK) yok. Uygulamanın oluşturduğu ve
eriştiği bütün veriler cihazınızda kalır. Bu belge, bu iddianın somut karşılığını anlatır:
hangi izin ne için isteniyor, veri nerede duruyor ve nasıl siliniyor.

Uygulama açık kaynaktır ve MIT lisansıyla yayımlanır. Bu politikadaki her ifade kaynak
kod üzerinden doğrulanabilir.

## 1. Toplamadığımız veriler

Aşağıdakilerin hiçbiri toplanmaz, tarafımıza iletilmez veya üçüncü taraflarla paylaşılmaz:

- İsim, e-posta, telefon numarası veya başka bir kimlik bilgisi
- Kullanım/analitik olayları, çökme raporları, cihaz tanımlayıcıları, reklam tanımlayıcıları
- Konum bilgisi
- Sağlık verisi
- Takvim etkinlikleri
- Alarmlarınız, alarm gruplarınız ve uygulama ayarlarınız

Uygulama izleme (tracking) yapmaz ve İzleme Şeffaflığı (App Tracking Transparency) izni
istemez. Uygulama içi satın alma yoktur; ödeme bilgisi hiçbir aşamada işlenmez.

## 2. Verileriniz nerede duruyor

Alarmlarınız, grup tanımlarınız, atlanacak günler ve tercihleriniz cihazınızın kendi
depolamasında (Apple'ın SwiftData deposu ve uygulamanın kendi ayar alanı) tutulur.
Bu alan, işletim sistemi tarafından uygulamaya ayrılmış korumalı alandır.

iPhone ile Apple Watch arasında alarm ve grup bilgisi, Apple'ın cihazdan cihaza çalışan
WatchConnectivity arayüzüyle doğrudan aktarılır. Bu aktarım iki cihazınız arasında kalır;
bizim ya da başka bir tarafın sunucusundan geçmez. Uygulamanın çalışması için internet
bağlantısı gerekmez.

Cihazınızın iCloud yedeklemesi açıksa, uygulama verisi iOS'un genel yedekleme davranışına
dahil olabilir. Bu, Apple'ın sunduğu bir işletim sistemi özelliğidir; Alarmo'nun kendi
bulut senkronizasyonu yoktur.

## 3. İzinler

Aşağıdaki izinlerin tamamı isteğe bağlıdır. Hiçbirini vermeseniz de alarm kurabilir,
gruplayabilir ve kullanabilirsiniz.

### 3.1 Bildirimler

Alarmın çalabilmesi için kullanılır. iOS 17-25 sürümlerinde alarmlar yerel bildirim olarak
planlanır. Bildirimler cihazda oluşturulur ve cihazda kalır; uzaktan gönderilen (push)
bildirim kullanılmaz, dolayısıyla cihaz belirteci (device token) üretilmez ve iletilmez.

### 3.2 Sağlık (HealthKit) — isteğe bağlı, yalnızca okuma

Yalnızca **uyku analizi** verisi ve yalnızca **okuma** amaçlı istenir. Amaç tek: Apple
Watch'ta, uyanma penceresi içindeyken "uyandın mı?" sorusunun gösterilip gösterilmeyeceğine
karar vermek. Cevabı siz verirsiniz; hiçbir alarm sizin onayınız olmadan kapanmaz.

- Alarmo Sağlık uygulamasına **veri yazmaz**.
- Okunan sağlık verisi cihaz dışına **çıkarılmaz**, kaydedilmez, reklam veya pazarlama
  amacıyla **kullanılmaz**, kimseyle **paylaşılmaz**.
- Okunan veri yalnızca o anki karar için bellekte değerlendirilir.
- İzni vermezseniz veya sonradan geri alırsanız, yalnızca otomatik uyanma sorusu devre dışı
  kalır. Alarmlar ve grup iptali normal çalışmaya devam eder.

Not: Info.plist dosyasında bir "sağlık verisi güncelleme" açıklaması bulunur. Bu, sistemin
izin formunun gerektirdiği bir metindir; uygulama fiilen sağlık verisi yazmaz.

### 3.3 Takvim — isteğe bağlı, varsayılan kapalı

Bu özellik kurulumdan sonra **kapalı** gelir; Ayarlar'dan "Takvimden atlama önerileri"ni
açmadıkça takvim izni istenmez ve takviminize erişilmez. Açtığınızda uygulama, sistem
takviminizdeki izin/tatil türü günleri tespit edip "bu gün için alarmı atlayalım mı?" diye
önerir. Etkinlik bilgileri yalnızca cihazda değerlendirilir; saklanmaz ve gönderilmez.
Özelliği kapattığınızda erişim sona erer.

### 3.4 AlarmKit (iOS 26 ve üzeri)

iOS 26'da alarmın kilit ekranında tam ekran çalabilmesi ve odak modlarını geçebilmesi için
sistemin AlarmKit çerçevesi kullanılır. Bu izin yalnızca alarmın çalmasını sağlar; herhangi
bir veri okumaz veya iletmez.

## 4. Çocuklar

Alarmo çocuklara yönelik değildir ve hiç kimseden, yaşı ne olursa olsun, kişisel veri
toplamaz.

## 5. Verilerinizin silinmesi

Uygulama içinde bir alarmı, grubu veya atlanan günü sildiğinizde kayıt cihazınızdan silinir.
Uygulamayı iPhone'unuzdan ve Apple Watch'unuzdan kaldırdığınızda, uygulamanın oluşturduğu
tüm veriler işletim sistemi tarafından silinir. Bizde sizin hiçbir veriniz bulunmadığı için
bize yapılacak bir silme talebi gerekmez.

Sağlık ve takvim izinlerini istediğiniz zaman iOS Ayarlar üzerinden geri alabilirsiniz
(Ayarlar → Gizlilik ve Güvenlik → Sağlık / Takvimler).

## 6. Haklarınız

KVKK ve GDPR gibi düzenlemeler; verilere erişme, düzeltme, silme ve taşıma haklarını
tanır. Alarmo sizin adınıza hiçbir veri işlemediği ve saklamadığı için bu hakların
konusu olabilecek bir kayıt tarafımızda mevcut değildir. Verilerinizin tamamı sizin
kontrolünüzdeki cihazdadır.

## 7. Üçüncü taraflar

Uygulamada üçüncü taraf analitik, reklam, çökme raporlama veya izleme bileşeni yoktur.
Kullanılan tüm çerçeveler Apple'ın işletim sistemiyle gelen sistem çerçeveleridir.

## 8. Bu politikadaki değişiklikler

Politika değişirse bu belgenin yürürlük tarihi güncellenir ve değişiklik uygulama deposunda
yayımlanır. Veri toplamaya başlamamızı gerektirecek bir değişiklik planlanmıyor; böyle bir
durum olursa sürüm notlarında açıkça belirtilir.

## 9. İletişim

Sorularınız için: `ggoktugoktay@gmail.com`
