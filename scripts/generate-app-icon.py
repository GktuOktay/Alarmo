#!/usr/bin/env python3
"""Alarmo uygulama simgesini üretir (iOS light/dark/tinted + watchOS).

Tasarım kararları:

* Simge tam ekran (full-bleed) bir kadran. iOS'un Saat uygulamasında olduğu
  gibi kadran çerçevesiz biter; ikon maskesi kadranın kendisi olur. Küçük
  boyutlarda (Ayarlar listesi, Spotlight) bu kurgu, ortada duran küçük bir
  glif kurgusundan çok daha okunaklıdır.
* Kadran dili mekanik saatten alındı: baton indeksler (yuvarlak uçlu çubuk
  değil, düz kenarlı çubuk), 12'de çift indeks, dauphine akrep/yelkovan —
  tabanda geniş, uçta sivri. Yuvarlak uçlar ve eşit kalınlıkta çubuklar
  "uygulama grafiği" gibi duruyordu; bu geometri saat gibi duruyor.
* Vurgu rengi kehribar sarı yerine şampanya altını. Aynı yerde duruyor
  (12 indeksi ve göbek) ama ucuz sarı yerine metal hissi veriyor.
* İç ölçek halkası (chapter ring) indeksleri bir çembere oturtuyor. Kadranı
  serbestçe dağılmış çizgiler yığını olmaktan çıkaran şey bu halka.
* İşaretler 0.44R'de biter; iOS ikon maskesinin köşe yarıçapı ile arada
  ~%6 güvenlik boşluğu kalır, hiçbir işaret kırpılmaz.
* Akrep/yelkovan 7:00'ı gösterir — uygulamanın konusu sabah alarmı.
* Çizim 4096'da yapılıp 1024'e indiriliyor; Pillow'un kendi kenar
  yumuşatması yerine süper-örnekleme kullanılıyor.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

SUPERSAMPLE = 4
OUT = 1024
S = OUT * SUPERSAMPLE

ROOT = Path(__file__).resolve().parent.parent
IOS = ROOT / "AlarmApp-iOS/Assets.xcassets/AppIcon.appiconset"
WATCH = ROOT / "AlarmApp-Watch/Assets.xcassets/AppIcon.appiconset"

# Her tema: (üst arka plan, alt arka plan, işaret, vurgu, halka)
THEMES = {
    "light": (
        (252, 250, 245),
        (231, 225, 214),
        (26, 24, 21),
        (176, 134, 45),
        (26, 24, 21, 38),
    ),
    "dark": (
        (23, 29, 43),
        (7, 9, 15),
        (240, 235, 224),
        (206, 165, 78),
        (240, 235, 224, 46),
    ),
    # tinted: iOS gri tonlu görseli alıp kullanıcının seçtiği rengi uygular,
    # bu yüzden burada renk yok, yalnızca parlaklık hiyerarşisi var.
    "tinted": (
        (22, 22, 22),
        (0, 0, 0),
        (255, 255, 255),
        (170, 170, 170),
        (255, 255, 255, 46),
    ),
}


def gradient(top, bottom):
    """Dikey doğrusal geçiş — Apple ikonlarındaki hafif derinlik hissi."""
    img = Image.new("RGB", (1, OUT))
    px = img.load()
    for y in range(OUT):
        t = y / (OUT - 1)
        px[0, y] = tuple(round(a + (b - a) * t) for a, b in zip(top, bottom))
    return img.resize((S, S), Image.Resampling.BICUBIC)


def polar(angle_deg, radius):
    """Saat açısı (12 = 0°, saat yönünde) → piksel koordinatı."""
    rad = math.radians(angle_deg - 90)
    return S / 2 + math.cos(rad) * radius * S, S / 2 + math.sin(rad) * radius * S


def offset(angle_deg, radius, sideways):
    """Işın üzerinde `radius`, ışına dik olarak `sideways` kadar kaymış nokta."""
    rad = math.radians(angle_deg - 90)
    cx = S / 2 + math.cos(rad) * radius * S
    cy = S / 2 + math.sin(rad) * radius * S
    return cx - math.sin(rad) * sideways * S, cy + math.cos(rad) * sideways * S


def baton(draw, angle, r_from, r_to, width, fill):
    """Düz kenarlı indeks çubuğu. Uçları yuvarlatılmaz — saat kadranlarındaki
    uygulama indeksleri keskin biter, yuvarlak uç grafiği yumuşatıp ucuzlatır."""
    half = width / 2
    draw.polygon(
        [
            offset(angle, r_from, -half),
            offset(angle, r_to, -half),
            offset(angle, r_to, half),
            offset(angle, r_from, half),
        ],
        fill=fill,
    )


def dauphine(draw, angle, tail, tip, base_width, fill):
    """Dauphine ibre: göbekte geniş, uçta sivri. Tek parça altıgen; iki yandan
    daralan siluet ibreye yön ve ağırlık veriyor, eşit kalınlıktaki çubuk ise
    yalnızca "çizgi" gibi okunuyor."""
    half = base_width / 2
    # Omuz uca yakın: ibre boyunun büyük kısmında geniş kalıyor, yalnızca son
    # bölümde sivriliyor. Tabandan itibaren sivrilen bir ibre 40 pt'de yok oluyor.
    shoulder = tip * 0.62
    draw.polygon(
        [
            offset(angle, -tail, -half * 0.55),
            offset(angle, shoulder, -half),
            offset(angle, tip, 0),
            offset(angle, shoulder, half),
            offset(angle, -tail, half * 0.55),
        ],
        fill=fill,
    )


def render(theme):
    top, bottom, mark, accent, ring = THEMES[theme]
    img = gradient(top, bottom).convert("RGBA")
    overlay = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)

    # Ölçek halkası — indekslerin iç uçlarının oturduğu çember.
    r = 0.352 * S
    d.ellipse(
        (S / 2 - r, S / 2 - r, S / 2 + r, S / 2 + r),
        outline=ring,
        width=round(0.0055 * S),
    )

    # 12 saat indeksi. 60 dakika çizgisi denendi ve bırakıldı: 40 pt'de ince
    # çizgiler birbirine karışıp kadranı gri bir halkaya çeviriyordu.
    for i in range(1, 12):
        baton(d, i * 30, 0.352, 0.442, 0.0330, mark)

    # 12'de çift indeks — mekanik saatlerin standart yön işareti. Kadranın
    # üstünü tek bakışta bulunur kılan detay.
    for side in (-1, 1):
        baton(d, 0 + side * 2.5, 0.352, 0.442, 0.0250, accent)

    # 7:00 — akrep 210°, yelkovan 0°. Yelkovan 12 indeksine değmeden bitiyor:
    # uçlar birleşince ikisi tek bir uzun çubuk gibi okunuyordu.
    dauphine(d, 0, 0.030, 0.318, 0.0620, mark)     # yelkovan
    dauphine(d, 210, 0.030, 0.208, 0.0780, mark)   # akrep

    # Göbek: altın disk + koyu merkez. İbrelerin kuyruklarını tamamen örter.
    for radius, color in ((0.046, accent), (0.016, mark)):
        r = radius * S
        d.ellipse((S / 2 - r, S / 2 - r, S / 2 + r, S / 2 + r), fill=color)

    img.alpha_composite(overlay)
    return img.convert("RGB").resize((OUT, OUT), Image.Resampling.LANCZOS)


def main():
    for theme, name in (
        ("light", "AppIcon.png"),
        ("dark", "AppIcon-dark.png"),
        ("tinted", "AppIcon-tinted.png"),
    ):
        render(theme).save(IOS / name)
        print("yazıldı:", (IOS / name).relative_to(ROOT))

    # watchOS ikonu her zaman koyu sistem arka planı üzerinde durur.
    render("dark").save(WATCH / "AppIcon.png")
    print("yazıldı:", (WATCH / "AppIcon.png").relative_to(ROOT))


if __name__ == "__main__":
    main()
