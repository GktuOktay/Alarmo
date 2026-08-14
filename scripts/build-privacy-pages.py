#!/usr/bin/env python3
"""Gizlilik politikası markdown'larından GitHub Pages sayfalarını üretir.

App Store Connect gizlilik politikası için genel bir URL zorunlu tutuyor; markdown
dosyası yetmiyor. Bu script `store/` altındaki iki kaynağı `docs/gizlilik/` ve
`docs/privacy/` altında tek dosyalık, dış bağımlılığı olmayan HTML'e çevirir.

    python3 scripts/build-privacy-pages.py

Kaynak metin değişince yeniden çalıştır; HTML elle düzenlenmez.
"""

import html
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent

# (kaynak markdown, çıktı dizini, sayfa dili, diğer dile geçiş bağlantısının metni ve hedefi)
SAYFALAR = [
    ("store/gizlilik-politikasi.md", "docs/gizlilik", "tr", "English", "../privacy/"),
    ("store/privacy-policy.md", "docs/privacy", "en", "Türkçe", "../gizlilik/"),
]

SABLON = """<!doctype html>
<html lang="{dil}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{baslik}</title>
<meta name="color-scheme" content="light dark">
<style>
:root {{
  --zemin: #ffffff;
  --metin: #1c1c1e;
  --soluk: #6b6b70;
  --cizgi: #e3e3e6;
  --vurgu: #0b5fd0;
  --kod-zemin: #f2f2f5;
}}
@media (prefers-color-scheme: dark) {{
  :root {{
    --zemin: #131316;
    --metin: #ececf0;
    --soluk: #9b9ba3;
    --cizgi: #2c2c31;
    --vurgu: #6ea8ff;
    --kod-zemin: #1e1e23;
  }}
}}
* {{ box-sizing: border-box; }}
body {{
  margin: 0;
  padding: 3rem 1.25rem 5rem;
  background: var(--zemin);
  color: var(--metin);
  font: 17px/1.65 -apple-system, BlinkMacSystemFont, "Segoe UI", system-ui, sans-serif;
  -webkit-text-size-adjust: 100%;
}}
main {{ max-width: 44rem; margin: 0 auto; }}
h1 {{ font-size: 1.9rem; line-height: 1.2; margin: 0 0 1.5rem; letter-spacing: -0.02em; }}
h2 {{ font-size: 1.3rem; margin: 2.75rem 0 0.75rem; letter-spacing: -0.01em; }}
h3 {{ font-size: 1.05rem; margin: 2rem 0 0.5rem; }}
p, li {{ margin: 0 0 0.9rem; }}
ul {{ padding-left: 1.25rem; }}
a {{ color: var(--vurgu); }}
code {{
  background: var(--kod-zemin);
  padding: 0.15em 0.4em;
  border-radius: 4px;
  font-size: 0.9em;
  font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
  word-break: break-word;
}}
.ust {{
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  gap: 1rem;
  flex-wrap: wrap;
  padding-bottom: 1.25rem;
  margin-bottom: 2rem;
  border-bottom: 1px solid var(--cizgi);
  font-size: 0.9rem;
  color: var(--soluk);
}}
.ust strong {{ color: var(--metin); font-weight: 600; }}
.kunye p {{ margin: 0.2rem 0; color: var(--soluk); font-size: 0.95rem; }}
.kunye {{ margin-bottom: 2rem; }}
footer {{
  margin-top: 3.5rem;
  padding-top: 1.25rem;
  border-top: 1px solid var(--cizgi);
  color: var(--soluk);
  font-size: 0.875rem;
}}
</style>
</head>
<body>
<main>
<div class="ust"><strong>Alarmo</strong><a href="{diger_hedef}">{diger_metin}</a></div>
{govde}
<footer>{dipnot}</footer>
</main>
</body>
</html>
"""

DIPNOT = {
    "tr": 'Alarmo açık kaynaktır. Kaynak kod: '
          '<a href="https://github.com/GktuOktay/AlarmApp">github.com/GktuOktay/AlarmApp</a>',
    "en": 'Alarmo is open source. Source code: '
          '<a href="https://github.com/GktuOktay/AlarmApp">github.com/GktuOktay/AlarmApp</a>',
}


def satir_ici(metin: str) -> str:
    """Kaçırılmış metin üzerinde `kod` ve **kalın** işaretlerini HTML'e çevirir."""
    metin = html.escape(metin)
    metin = re.sub(r"`([^`]+)`", r"<code>\1</code>", metin)
    metin = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", metin)
    return metin


def markdown_to_html(kaynak: str) -> tuple[str, str]:
    """(sayfa başlığı, gövde HTML'i) döndürür. Kaynak dosyalar sınırlı bir markdown
    alt kümesi kullanıyor: başlıklar, paragraflar, listeler, kalın ve satır içi kod."""
    satirlar = kaynak.splitlines()
    baslik = ""
    parcalar: list[str] = []
    paragraf: list[str] = []
    liste: list[str] = []
    kunye_acik = False

    def paragrafi_kapat():
        nonlocal paragraf, kunye_acik
        if not paragraf:
            return
        birlesik = " ".join(paragraf)
        # Künye satırları (**Yürürlük tarihi:** …) tek blokta, küçük punto ile durur
        if birlesik.startswith("**") and "  \n" not in birlesik and kunye_acik:
            parcalar.append(f"<p>{satir_ici(birlesik)}</p>")
        else:
            parcalar.append(f"<p>{satir_ici(birlesik)}</p>")
        paragraf = []

    def listeyi_kapat():
        nonlocal liste
        if not liste:
            return
        ogeler = "".join(f"<li>{satir_ici(o)}</li>" for o in liste)
        parcalar.append(f"<ul>{ogeler}</ul>")
        liste = []

    for ham in satirlar:
        satir = ham.rstrip()
        if not satir.strip():
            paragrafi_kapat()
            listeyi_kapat()
            continue
        if satir.startswith("# "):
            paragrafi_kapat()
            listeyi_kapat()
            baslik = satir[2:].strip()
            parcalar.append(f"<h1>{satir_ici(baslik)}</h1>")
            kunye_acik = True
            continue
        if satir.startswith("### "):
            paragrafi_kapat()
            listeyi_kapat()
            parcalar.append(f"<h3>{satir_ici(satir[4:].strip())}</h3>")
            continue
        if satir.startswith("## "):
            paragrafi_kapat()
            listeyi_kapat()
            kunye_acik = False
            parcalar.append(f"<h2>{satir_ici(satir[3:].strip())}</h2>")
            continue
        # Künye satırları (**Yürürlük tarihi:** …) markdown'da satır sonu işareti
        # taşımıyor; her biri kendi satırında durmalı, paragrafa katılmamalı.
        if kunye_acik and re.match(r"\*\*[^*]+:\*\*", satir):
            paragrafi_kapat()
            listeyi_kapat()
            parcalar.append(f"<p>{satir_ici(satir.strip())}</p>")
            continue
        if satir.startswith("- "):
            paragrafi_kapat()
            liste.append(satir[2:].strip())
            continue
        if liste:
            # Liste öğesinin devamı: girintili sarma satırı
            liste[-1] += " " + satir.strip()
            continue
        paragraf.append(satir.strip())

    paragrafi_kapat()
    listeyi_kapat()

    # Başlığın hemen ardındaki künye paragraflarının tamamı tek kutuda toplanır
    son = 1
    while son < len(parcalar) and parcalar[son].startswith("<p><strong>"):
        son += 1
    if son > 1:
        kunye = "".join(parcalar[1:son])
        parcalar[1:son] = [f'<div class="kunye">{kunye}</div>']

    return baslik, "\n".join(parcalar)


def main() -> None:
    for kaynak_yolu, cikti_dizini, dil, diger_metin, diger_hedef in SAYFALAR:
        kaynak = (ROOT / kaynak_yolu).read_text(encoding="utf-8")
        baslik, govde = markdown_to_html(kaynak)
        sayfa = SABLON.format(
            dil=dil,
            baslik=html.escape(baslik),
            govde=govde,
            diger_metin=diger_metin,
            diger_hedef=diger_hedef,
            dipnot=DIPNOT[dil],
        )
        hedef = ROOT / cikti_dizini
        hedef.mkdir(parents=True, exist_ok=True)
        (hedef / "index.html").write_text(sayfa, encoding="utf-8")
        print(f"yazıldı: {cikti_dizini}/index.html  ({len(sayfa)} bayt)")

    # Jekyll'i devre dışı bırak: sayfalar düz HTML, işlenmelerine gerek yok
    (ROOT / "docs" / ".nojekyll").write_text("", encoding="utf-8")
    print("yazıldı: docs/.nojekyll")


if __name__ == "__main__":
    main()
