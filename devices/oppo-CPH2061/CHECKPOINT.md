# CHECKPOINT: OPPO A52 (CPH2061), Android 11

**Status: SELESAI (18 Desember 2026).** Pembersihan dan optimasi sudah rampung dan terverifikasi
lewat restart sungguhan. Tidak ada pekerjaan lanjutan yang wajib di HP ini.

## Hasil akhir

| | Awal | Akhir |
|---|---|---|
| Paket aktif | 366 | **302** |
| RAM tersedia | sekitar 2,2 GB | **sekitar 3,8 GB** |
| Penyimpanan terpakai | 24% | **16%** |
| Animasi | 1x | **0** (instan) |
| Layar | 60 Hz | 60 Hz (batas fisik, tidak bisa dinaikkan) |
| Crash / ANR setelah restart | - | **0 / 0** |

Kelancaran (60 Hz, batas 16,7 ms per frame): layar utama 1,2% frame patah, Pengaturan 1,3%.
Satu-satunya yang masih berat adalah **panel notifikasi** (sekitar 35% patah); SystemUI sudah
terkompilasi penuh, jadi tidak bisa diperbaiki lewat adb.

## Yang diubah

- **Dihapus untuk user 0 (56 paket)**, daftar di `removed.txt`: aplikasi Google yang tidak dipakai,
  pelacak Facebook, iklan dan statistik OPPO, Galeri/File/Kalkulator/Cuaca-utilitas OPPO, Game
  Space, layanan push dan log. Semua bisa dipulihkan dengan `cmd package install-existing`.
- **Dinonaktifkan/dibatasi (4)**, `neutralized.txt`: App Market, OpenID, Theme Store (nonaktif);
  Game Center (hanya notifikasi dan latar dibatasi).
- **Dihapus penuh atas permintaan:** CapCut dan TikTok.
- **Setelan:** animasi 0, `ble_scan_always_enabled=0`, Private DNS **AdGuard** (`dns.adguard-dns.com`,
  terverifikasi: iklan diblokir, domain QRIS tetap resolve, stabil setelah WiFi disambung ulang).
- **Privasi:** akses baca-notifikasi `com.coloros.deepthinker` dicabut. Akses ini **kembali sendiri
  setelah restart**, cabut lagi dengan
  `cmd notification disallow_listener com.coloros.deepthinker/com.coloros.eventhub.listener.NotificationListener`.

## JANGAN dihapus

`com.coloros.weather.service` dan `com.coloros.weather2`. Widget cuaca di panel Pengaturan Cepat
SystemUI mendaftarkan observer ke provider `com.coloros.weather.service.provider.data`. Tanpa itu
SystemUI crash berulang dan layar kunci kedip tanpa bisa disentuh (insiden 18 Desember, pagi).

## Cara memulihkan

- Semua sekaligus: `bash ~/tools/android/a52-pulihkan.sh` (HP dicolok USB; laptop sudah dipercaya).
- Satu aplikasi: `adb shell cmd package install-existing <paket>`.
- Factory reset mengembalikan semuanya, tetapi menghapus data (2FAS, Telegram, Termux).

## Yang tersisa untuk pengguna

1. Matikan **Debugging USB** (dan nirkabel) bila sudah tidak dipakai, serta "Nonaktifkan pemantauan
   izin" di Opsi pengembang.
2. **Sinyal SIM belum beres**, dan ini sudah ada sebelum bersih-bersih (catatan radio menunjukkan
   sejak paling lambat 17 Desember). SIM 1 (XL) tidak menemukan jaringan; SIM 2 (Tri) hanya
   panggilan darurat lewat menara Telkomsel 2G. Belum dicek: IMEI di imei.kemenperin.go.id, dan
   tukar kartu ke HP lain.
3. Chrome dan Telegram masih boleh memasang APK dari luar Play Store (pengguna memilih tidak
   mengubahnya). Patch keamanan HP: Februari 2024 (tidak bisa diperbaiki).
4. Setelah restart: nyalakan WiFi bila mati, buka kunci layar sekali supaya aplikasi QRIS berjalan,
   dan cabut lagi akses `deepthinker`.

## Pelajaran untuk adb-kit

- Hapus paket sistem OEM **bertahap**, restart sungguhan setelah tiap batch, dan baru lanjut.
  Menghapus 66 paket sekaligus lalu restart membuat SystemUI crash.
- `doctor` setelah penghapusan tidak cukup; uji restart selagi HP masih tersambung lewat USB.
- Nyalakan dan percayai **Debugging USB** sebelum debloat: Debugging nirkabel mati setelah restart,
  sedangkan USB yang sudah dipercaya tetap bisa dipakai walau layar tidak bisa disentuh.
- ColorOS menolak `settings put` sampai "Nonaktifkan pemantauan izin" dinyalakan.
- Tes frame lewat `dumpsys gfxinfo` + `input swipe` valid untuk jank, dan layar kunci tidak bisa
  di-screenshot.
