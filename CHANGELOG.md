# Sürüm Notları

Bu dosya Alarmo sürüm notlarını **son kullanıcıya** yönelik, sade Türkçe ile tutar.

---

## Yayınlanmamış

---

## 1.1.0 — 17 Eylül 2026

### Bu sürümde

- **iCloud senkronizasyonu:** Alarmların artık tüm cihazlarında güncel kalıyor. Telefonda eklediğin alarm Watch'ta, iPad'de — her yerde görünür.
- **Siri ve Kısayollar:** "Alarmo'da alarm kur", "Alarmlarımı listele" gibi sesli komutlarla alarmlarını ellerini kullanmadan yönet.
- **Mac desteği:** Alarmo artık macOS'ta da çalışıyor.
- **İzin ekranı iyileştirildi:** Bildirim, Sağlık ve Takvim izinleri sistem diyaloğunu doğru sırayla açıyor; izin verirken bir daha ayarlara gitmen gerekmiyor.
- **Alarm çalarken titreşim:** Destekleyen cihazlarda alarm çalarken el bileğinde ve telefonda belirgin bir titreşim hissedeceksin.
- **Kararlılık ve düzeltmeler:** Geçmiş ekranındaki kilitlenme giderildi, iOS 26 navigasyon uyumluluğu iyileştirildi.

---

## 1.0.2 — 14 Ağustos 2026

### Bu sürümde

- Uygulamanın adı **Alarmo** oldu. Alarmların, grupların ve ayarların hiçbiri değişmedi.
- Yeni uygulama simgesi: küçük bir çalar saat çizimi yerine ekranı dolduran bir kadran. Açık ve koyu görünüme ayrı ayrı uyar.
- Ana ekrana eklenebilen üç araç takımı geldi:
  - **Sonraki alarm** (küçük): sonraki saat ve o gün kaç alarm kaldığı. Bir alarm çaldıktan sonra yerini "Uyandım" düğmesine bırakır.
  - **Grup şeridi** (orta): grubun sonraki alarmı ve kalan saatleri yan yana.
  - **Alarm listesi** (büyük): bugün kalan tüm alarmlar, hangi gruba ait olduklarıyla birlikte.
- Araç takımındaki "Uyandım" düğmesi uygulamayı açar ve o grubun kalan alarmlarını susturur — çalan alarmı bilekten kapatmakla aynı sonuç.
- Uygulamanın bütün ekranlarını görüntülerle anlatan bir kullanım kılavuzu eklendi: `docs/gorsel-kilavuz.md` (İngilizcesi `docs/visual-guide.en.md`).

---

## 1.0.1 — 10 Ağustos 2026

Kullanıcıya görünen bir değişiklik yok. Uygulamanın iç yapısı düzenlendi.

### Bu sürümde

- Alarm verisini yöneten kod konusuna göre ayrıldı. Davranış aynı; amaç ileride hata yapma ihtimalini azaltmak.

---

## 1.0.0 — 10 Ağustos 2026

İlk kararlı sürüm. Alarm grupları, takvimden gün atlama ve Apple Watch desteği tamam.

### Bu sürümde

- Alarmlarını gruplarsın; biri çaldığında "Grup — bugün" ile o gruptaki kalan alarmları tek dokunuşla kapatırsın. Ertesi gün her şey yerli yerinde durur.
- Tatile çıkarken günleri takvimden önceden işaretlersin, o günler alarm çalmaz.
- İstersen sistem takvimindeki izin ve tatil günlerini okuyup atlama önerir. Bu ayar kapalı gelir.
- Apple Watch uygulaması telefon yanında olmasa da çalışır; alarmı bilekten kapatır, erteler veya grubun tamamını susturursun.
- Sağlık verisine izin verirsen, uyanmış olabileceğini düşündüğünde Watch sorar. Sen onaylamadan hiçbir alarm kapanmaz.
- iOS 26'da alarm kilit ekranında tam ekran çalar ve odak modlarını geçer.
- Haftanın yedi günü için ayrı uyku ve uyanma saati tutan haftalık program.
- Arayüz yedi dilde: Türkçe, İngilizce, Fransızca, İspanyolca, Rusça, Çince ve Arapça.

### Bilmen gerekenler

- Apple Saat uygulamasındaki Uyku Programı otomatik okunmaz; uygulamadaki haftalık program ayrıdır.
- Veriler cihazda kalır. Hesap açman gerekmez, hiçbir şey sunucuya gönderilmez.

---

## 0.0.8 — 8 Ağustos 2026

Alarm ekleme ekranı sadeleşti; Watch’ta alarmı kapattıktan sonra grup için “Uyandın mı?” önerisi geldi. Geliştirme sürümü.

### Bu sürümde

- Alarm eklerken tekrar varsayılan olarak kapalı; ayrıntılar (tekrar, ertele, ses, grup…) kapalı bölümlerde.
- Zil sesini açılır menüden seçersin.
- Watch’ta bir alarmı kapatınca, aynı grupta kalan alarm varsa “Uyandın mı? Bu gruptaki kalan alarmları kapatayım mı?” diye sorulur; “Hayır” dersen kalanlar çalmaya devam eder.

### Bilmen gerekenler

- Apple Saat uygulamasındaki Uyku Programı otomatik okunmaz; uygulamadaki Uyku kartı ayrıdır.
- Soruya cevap vermezsen veya “Hayır” dersen alarmlar planlandığı gibi çalar.

---

## 0.0.7 — 7 Ağustos 2026

Erteleme süresi, Saat benzeri liste, çalma seçenekleri ve Watch’ta “Uyandın mı?” sorusu geldi. Geliştirme sürümü.

### Bu sürümde

- Her alarm için ertelemeyi açıp kapatabilir, süreyi (ör. 9 dk) ayarlayabilirsin.
- Alarmlar listesi Saat hissiyle düzenlendi: üstte Uyku | Uyanma Zamanı, altta Diğer.
- Alarm çalınca Kapat, Ertele ve Daha fazla seçenekleri var; grup bugünü, önümüzdeki 3 saat veya bugünkü tüm alarmları kapatabilirsin.
- Watch, uyanmış olabileceğini düşünürse “Uyandın mı?” diye sorar; onaylamadan kalan alarmlar kapanmaz.
- Ayarlar’da “Otomatik uyanma sorusu” açılıp kapatılabilir.

### Bilmen gerekenler

- Watch ile telefonun gerçek cihazda birlikte senkronu henüz insan tarafından doğrulanmadı; simülatörde sınırlı kalabilir.
- Soruya cevap vermezsen veya “Hayır” dersen alarmlar planlandığı gibi çalmaya devam eder.

---

## 0.0.6 — 7 Ağustos 2026

Alarm oluştururken ses seçebilir ve ses düzeyini ayarlayabilirsiniz.

### Bu sürümde

- Hazır seslerden birini seçersin; dokununca kısa önizleme çalar.
- Ses düzeyini kaydırıcıyla ayarlarsın.
- Alarm detayında seçili ses adı ve düzey yüzdesi görünür.

### Bilmen gerekenler

- Critical Alert yoksa düzey cihazın sistem sesine göre sınırlı kalabilir.
- Watch “Uyandım” hâlâ yok.

---

## 0.0.4 — 6 Ağustos 2026

Alarmlar artık cihaz bildirimlerine zamanlanıyor. Geliştirme sürümü; Critical Alert yok.

### Bu sürümde

- Grup oluşturunca gelecek alarmlar için bildirim planlanır.
- “Bugün kapat” hem listeyi hem bekleyen bildirimleri temizler.
- Grup detayında tek tek alarmları ve durumlarını görebilirsin.
- Bildirimde “Bugün Kapat” ve “Ertele (5 dk)” seçenekleri vardır.

### Bilmen gerekenler

- İlk açılışta bildirim izni ister.
- Simülatörde bildirimler sınırlı çalışabilir; gerçek cihazda daha doğru test edilir.
- Watch “Uyandım” henüz yok.

---

## 0.0.3 — 6 Ağustos 2026

Telefonda ilk gerçek ekranlar: grup listesi ve grup oluşturma.

---

## 0.0.2 — 6 Ağustos 2026

Alarm grubu üretim çekirdeği eklendi.

---

## 0.0.1 — 6 Ağustos 2026

Geliştirme iskeleti ve MIT lisansı.

---

## 0.0.0 — 6 Ağustos 2026

Ürün tanımı tamamlandı.
