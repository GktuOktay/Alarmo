# App Icon

Kaynak: `scripts/generate-app-icon.py` (Pillow). Simge elle çizilmiş bir PNG
değil, koddan üretilir; ölçüler değiştirilip yeniden çalıştırılabilir.

```bash
python3 scripts/generate-app-icon.py
```

Üretilen dosyalar:

| Dosya | Yer |
| --- | --- |
| `AppIcon.png` | iOS — açık görünüm |
| `AppIcon-dark.png` | iOS — koyu görünüm |
| `AppIcon-tinted.png` | iOS — renklendirilmiş görünüm (gri tonlu) |
| `AppIcon.png` | watchOS (koyu varyantın aynısı) |

## Tasarım

Tam ekran (full-bleed) bir kadran. Ortada duran küçük bir glif yerine kadranın
kendisi simge oluyor; Ayarlar listesi ve Spotlight gibi 29–40 pt boyutlarda
çok daha okunaklı. Akrep ve yelkovan 7:00'ı gösterir.

Kadranın dili mekanik saatten alındı:

- **Baton indeksler.** Yuvarlak uçlu çubuk değil, düz kenarlı çubuk. Yuvarlak
  uç grafiği yumuşatıp uygulama ikonuna benzetiyor; keskin uç saate.
- **12'de çift indeks.** Saatlerin standart yön işareti. Kadranın üstünü tek
  bakışta bulunur kılıyor, aynı zamanda tek renk vurgusunun durduğu yer.
- **Dauphine ibreler.** Boyunun büyük kısmında geniş, yalnızca uçta sivri.
  Eşit kalınlıktaki çubuk ibre yalnızca "çizgi" gibi okunuyordu; bu siluet
  ibreye yön ve ağırlık veriyor. Tabandan itibaren sivrilen bir ibre ise
  40 pt'de kayboluyor — omuz bilinçli olarak uca yakın tutuldu.
- **Ölçek halkası.** İndekslerin iç uçlarının oturduğu ince çember. Kadranı
  serbestçe dağılmış çizgiler yığını olmaktan çıkaran şey bu.
- **Şampanya altını vurgu** (açık: #B0862D, koyu: #CEA54E). Kehribar sarı
  denendi; parlak ama ucuz duruyordu.

Sadece 12 saat indeksi var. Önce 60 dakika çizgisiyle denendi; küçük boyutta
ince çizgiler birbirine karışıp kadranı gri bir halkaya çeviriyordu. Yelkovan
12 indeksine değmeden bitiyor — uçlar birleşince ikisi tek bir uzun çubuk gibi
okunuyordu.

Açık ve koyu varyantlar aynı geometriyi paylaşır, yalnızca arka plan geçişi ve
işaret rengi değişir — böylece görünüm değiştiğinde simge "başka bir simge"
gibi durmaz.

Eski simge Lucide `alarm-clock` glifine dayanıyordu (ISC lisansı); artık
kullanılmıyor, üretimde hiçbir üçüncü taraf varlık yok.
