# Alarmo sound pack

License bar: CC0 / public domain only.

The pack has two groups of files, listed separately below: six converted CC0 field
recordings, and eighteen tones synthesised for this project. Every file is mono IMA4 CAF
(`afconvert -f caff -d ima4`) for `UNNotificationSound(named:)` — notification-friendly
size, ≤30s. No Apple system UISounds are used.

## Recorded sources (CC0)

All six recordings are from [BigSoundBank](https://bigsoundbank.com/) (Joseph Sardin), released under [CC0 1.0 Universal](https://bigsoundbank.com/licenses.html).

| id | file | source URL | license | duration |
|---|---|---|---|---|
| classic_bell | classic_bell.caf | https://bigsoundbank.com/church-bell-s0135.html | CC0 | 0:17 |
| digital_beep | digital_beep.caf | https://bigsoundbank.com/digital-watch-beep-1-s2254.html | CC0 | ~0.4s |
| mechanical_ring | mechanical_ring.caf | https://bigsoundbank.com/mechanical-alarm-clock-long-ring-2-s1375.html | CC0 | 0:13 |
| electronic_buzz | electronic_buzz.caf | https://bigsoundbank.com/electronic-alarm-buzzer-1-s0035.html | CC0 | 0:22 |
| soft_chime | soft_chime.caf | https://bigsoundbank.com/2-pendulum-chimes-s3361.html | CC0 | 0:16 |
| radar_pulse | radar_pulse.caf | https://bigsoundbank.com/sonar-2-s1920.html | CC0 | 0:21 |

## Synthesised tones (original work)

These eighteen files contain no recorded material. They were generated programmatically
for this project in commit `bd395f6`, which raised the catalogue from six sounds to
twenty-four. No third party holds rights in them.

| id | file | origin | duration |
|---|---|---|---|
| alarm_classic_urgent | alarm_classic_urgent.caf | synthesised | 13.5s |
| ambulance_siren | ambulance_siren.caf | synthesised | 15.0s |
| beep_fast_high | beep_fast_high.caf | synthesised | 10.2s |
| beep_slow_low | beep_slow_low.caf | synthesised | 14.0s |
| buzzer_long | buzzer_long.caf | synthesised | 15.0s |
| buzzer_short | buzzer_short.caf | synthesised | 15.0s |
| chime_bells | chime_bells.caf | synthesised | 12.5s |
| digital_alarm | digital_alarm.caf | synthesised | 12.5s |
| double_beep | double_beep.caf | synthesised | 12.3s |
| gentle_wake | gentle_wake.caf | synthesised | 14.0s |
| morse_like | morse_like.caf | synthesised | 15.0s |
| old_clock | old_clock.caf | synthesised | 15.0s |
| police_siren | police_siren.caf | synthesised | 15.0s |
| rising_tone | rising_tone.caf | synthesised | 12.8s |
| siren_sweep | siren_sweep.caf | synthesised | 14.4s |
| soft_piano_like | soft_piano_like.caf | synthesised | 16.2s |
| space_alert | space_alert.caf | synthesised | 10.0s |
| triple_pulse | triple_pulse.caf | synthesised | 11.9s |

The generator script was not kept in the repository; the `.caf` files are the source of
record. Regenerating a tone means writing a new generator for it.

## Character notes

| id | Intended character | Actual source (honest) |
|---|---|---|
| classic_bell | bell / chime | Outdoor church bell (with faint birdsong) |
| digital_beep | short digital beep | Digital watch beep (~0.4 s) |
| mechanical_ring | mechanical alarm ring | Mechanical alarm clock, long ring #2 |
| electronic_buzz | electronic buzzer | Electronic alarm (buzzer) #1 |
| soft_chime | soft chime | Two pendulum clock chimes |
| radar_pulse | repeating pulse | Synthetic active sonar pulses (closest CC0 repeating pulse; not a radar UI tone) |

`default` has no bundled file (system notification sound).
