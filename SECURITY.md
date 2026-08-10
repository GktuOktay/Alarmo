# Güvenlik Politikası

*[English version below](#security-policy)*

## Desteklenen sürümler

| Sürüm | Destek |
|---|---|
| `0.0.x` (main) | ✅ Güvenlik düzeltmeleri `main` dalına uygulanır |
| Daha eski etiketler | ❌ |

Proje `0.x` geliştirme aşamasındadır; düzeltmeler yalnızca en güncel sürüme yapılır.

## Açık bildirme

**Güvenlik açığı için genel issue açma.**

İki yol var:

1. **Tercih edilen:** GitHub üzerinden özel bildirim —
   [Security ▸ Report a vulnerability](https://github.com/GktuOktay/AlarmApp/security/advisories/new)
2. E-posta: **ggoktugoktay@gmail.com** (konu satırına `AlarmApp güvenlik` yaz)

Lütfen şunları ekle:

- Etkilenen sürüm veya commit
- Yeniden üretim adımları
- Olası etki (veri, bildirim, cihaz erişimi)
- Varsa kavram kanıtı (proof of concept)

## Ne bekleyebilirsin

| Aşama | Hedef süre |
|---|---|
| İlk yanıt | 72 saat içinde |
| Değerlendirme sonucu | 7 gün içinde |
| Düzeltme veya azaltma planı | Ciddiyete göre, sonuçla birlikte paylaşılır |

Bu bir hobi projesidir; süreler taahhüt değil, iyi niyetli hedeflerdir. Bildirimin geçerliyse ve istersen, düzeltme notlarında sana teşekkür edilir.

## Kapsam

Bu depodaki koda ilişkin açıklar kapsamdadır. Özellikle ilgilendiğimiz alanlar:

- Alarmın sessizce iptal olmasına veya çalmamasına yol açan durumlar (bu projede güvenlik sorunu sayılır)
- Cihaz dışına veri sızması
- WatchConnectivity mesajlarıyla istenmeyen durum değişikliği tetiklenmesi
- HealthKit veya Takvim verisinin amaç dışı kullanımı

Apple'ın işletim sistemi veya çerçevelerindeki açıklar kapsam dışıdır; onları
[Apple Güvenlik Araştırmaları](https://security.apple.com/) üzerinden bildir.

## Gizlilik notu

AlarmApp local-first tasarlanmıştır: varsayılan olarak kullanıcı verisi dış
sunucuya gönderilmez, analitik SDK'sı kullanılmaz. HealthKit ve Takvim verisi
cihaz dışına çıkmaz.

---

# Security Policy

## Supported versions

| Version | Support |
|---|---|
| `0.0.x` (main) | ✅ Security fixes land on `main` |
| Older tags | ❌ |

This is a `0.x` project under active development; fixes are applied to the latest version only.

## Reporting a vulnerability

**Please do not open a public issue for a security vulnerability.**

Two options:

1. **Preferred:** private report through GitHub —
   [Security ▸ Report a vulnerability](https://github.com/GktuOktay/AlarmApp/security/advisories/new)
2. Email: **ggoktugoktay@gmail.com** (please put `AlarmApp security` in the subject)

Please include:

- Affected version or commit
- Steps to reproduce
- Potential impact (data, notifications, device access)
- A proof of concept, if you have one

## What to expect

| Stage | Target |
|---|---|
| First response | Within 72 hours |
| Triage outcome | Within 7 days |
| Fix or mitigation plan | Shared with the triage outcome, depending on severity |

This is a hobby project, so these are good-faith targets rather than guarantees.
If your report is valid and you'd like credit, you'll be acknowledged in the fix notes.

## Scope

Vulnerabilities in this repository's code are in scope. We are particularly interested in:

- Anything that causes an alarm to be silently cancelled or to not ring (treated as a security issue in this project)
- Data leaving the device
- WatchConnectivity messages triggering unintended state changes
- Misuse of HealthKit or Calendar data

Vulnerabilities in Apple's operating systems or frameworks are out of scope —
please report those to [Apple Security Research](https://security.apple.com/).

## Privacy note

AlarmApp is local-first by design: no user data is sent to a remote server by
default and no analytics SDK is used. HealthKit and Calendar data never leave
the device.
