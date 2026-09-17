# ASO Strateji — Alarmo
# Neden "alarmo" aramasında çıkmıyor?

Apple arama algoritması 3 faktöre bakar:
1. **Metadata relevance** — isim/subtitle/keyword'lerde geçiyor mu?
2. **Engagement signals** — indirme sayısı, rating, yorum, oturum uzunluğu
3. **Conversion rate** — aramadan gelen kaç kişi indirir?

Yeni uygulama olduğundan 2 ve 3 sıfır. Bunu hızla çözmek için:
- App Store'a rating/review istemek (in-app `SKStoreReviewRequest`)
- Sosyal paylaşım / ilk kullanıcı edinimi
- Metadata'yı maksimum kapsam için optimize etmek

---

## Kritik Sorun: Subtitle Boşa Gidiyor

Şu anki subtitle:
- TR: "Tek onay, kalan alarmlar susar" → hiç arama yapılmayan özgün cümle
- EN: "Confirm once, silence the rest" → aynı sorun

Subtitle 30 karakter ve doğrudan **arama indeksine** girer. Bu 30 karakteri yüksek hacimli kelimelerle doldurmak gerekiyor.

---

## Güncellenmiş Metadata

### Uygulama Adı (değişmesi gerekmiyor)
```
Alarmo: Alarm Grupları          (TR)
Alarmo: Alarm Groups            (EN)
```
"Alarmo" adın içinde → zaten indekslenir.

---

### Subtitle — 30 karakter (ANA DEĞİŞİKLİK)

**Türkçe (29/30)**
```
Akıllı alarm, uyku takibi
```
Yakalanan kelimeler: akıllı alarm, uyku, takip

**English (28/30)**
```
Smart alarm & sleep tracker
```
Yakalanan kelimeler: smart alarm, sleep, tracker

---

### Keywords — 100 karakter (virgülle, boşluksuz)

**Türkçe (99/100)**
```
çalar saat,uyandır,sabah,erteleme,hatırlatıcı,siri,widget,icloud,grup,tatil,uyku düzeni
```

Değişen mantık:
- "alarm" → adda ve subtitle'da var, keyword'e koymaya gerek yok (Apple boşa sayar)
- "siri" eklendi → v1.1.0'da Siri desteği geldi, artık geçerli
- "icloud" eklendi → v1.1.0'da iCloud sync geldi
- "widget" eklendi → 3 widget var
- "uyku düzeni" eklendi → haftalık uyku programı var
- "hatırlatıcı" eklendi → reminder aramalarını yakalar

**English (98/100)**
```
clock,wake up,snooze,reminder,siri,widget,icloud,group,schedule,sleep tracker,morning
```

Değişen mantık:
- "alarm" → adda var, çıkarıldı
- "sleep tracker" eklendi → yüksek hacimli, app'in HealthKit özelliğiyle örtüşüyor
- "siri", "icloud", "widget" eklendi → v1.1.0 özellikleri
- "schedule" eklendi → haftalık program özelliği

---

### Promosyon Metni (yayın gerektirmeden güncellenebilir)

**Türkçe (170/170)**
```
v1.1.0: iCloud sync, Siri desteği ve Mac uyumluluğu eklendi. Sabah alarmlarını gruplayın, Apple Watch'tan tek onay ile susturun.
```

**English (165/170)**
```
v1.1.0: iCloud sync, Siri shortcuts & Mac support added. Group your morning alarms and silence them with one tap from Apple Watch.
```

---

## Rating İsteği — Kod Eklenmesi Gerekiyor

**En kritik adım bu.** Apple, sıfır rating'li uygulamayı gömüyor.

`AlarmRingingView.swift` içinde alarm kapatıldıktan sonra (uyandıktan 30 sn):

```swift
import StoreKit

// Alarm dismiss olduktan sonra çağır
Task { @MainActor in
    try? await Task.sleep(for: .seconds(30))
    if let scene = UIApplication.shared.connectedScenes
        .compactMap({ $0 as? UIWindowScene }).first {
        SKStoreReviewController.requestReview(in: scene)
    }
}
```

**Ne zaman sormalı:**
- İlk kullanım değil (sinir bozar)
- 3. alarm dismiss'inden sonra → gerçek kullanıcı olduğu kanıtlandı
- UserDefaults ile kaç kez dismiss edildiğini say

---

## Diğer Görünürlük Adımları

### 1. App Store Connect — Kategori Kontrolü
Şu an: Utilities (birincil) + Productivity (ikincil)  
Öneri: Aynı kalabilir ama **"Health & Fitness"** ikincil kategori denenebilir.  
Neden: HealthKit ve uyku takibi var → bu kategorideki kullanıcılar alarm uygulaması arar.  
Risk: Inceleme notu bırakıldıysa değiştirme.

### 2. App Store Connect — In-App Events
v1.1.0 için bir "In-App Event" oluştur:  
- Event adı: "iCloud Sync & Siri Shortcuts"
- Türü: Major Update
- Bu arama sonuçlarında ayrı bir kart olarak gösterilir → ek keşfedilebilirlik

### 3. App Clip (gelecek)
Kısa vadede değil ama App Clip olan uygulamalar arama sıralamasında öncelik alır.

### 4. İlk 100 kullanıcı
Organik büyüme başlayana kadar:
- Reddit: r/shortcuts, r/apple, r/ios → gerçek use case paylaş
- ProductHunt → "Group your morning alarms" hook'uyla
- Twitter/X → uyku/alarm konusunda tweet atan hesaplara mention
- Türkçe: Ekşi Sözlük, Technopat → "sabah alarmı" konularında

---

## Özet: Şu An Yapılacak

| # | Aksiyon | Süre | Etki |
|---|---------|------|------|
| 1 | Subtitle güncelle (metadata değişikliği) | 2 dk | Orta |
| 2 | Keywords güncelle | 2 dk | Orta |
| 3 | Promosyon metni güncelle | 1 dk | Düşük |
| 4 | SKStoreReviewRequest kodu ekle | 30 dk | **Yüksek** |
| 5 | In-App Event oluştur (App Store Connect) | 10 dk | Orta |
| 6 | İlk kullanıcı edinimi (sosyal) | Sürekli | **Yüksek** |
