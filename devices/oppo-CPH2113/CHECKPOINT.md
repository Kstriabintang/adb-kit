# CHECKPOINT — OPPO Reno4 (CPH2113)

> **Device:** OPPO Reno4 (CPH2113) · ColorOS 12.1 · Android 12 (SDK 31) · Snapdragon 720G (atoll) · RAM 8GB · Layar 1080×2400 AMOLED **60Hz tetap** · Storage 107GB
> **Resume cepat:** ucapkan **"lanjut HP oppo"**. Lihat juga `konteks-hp.txt` di folder ini.
> **Terakhir update:** 2026-10-24

---

## 0) MASALAH UTAMA
**Tombol power RUSAK FISIK.** Dites via `getevent -lt`: menekan tombol power (event0 `qpnp_pon` / event4 `qwerty`) menghasilkan **0 sinyal KEY_POWER**, padahal tombol volume (event3 `gpio-keys`) & layar sentuh (event1) normal. Jadi "tenggelam" = kontak dalam putus, bukan sekadar seret. **Fix permanen = servis ganti flex tombol power.** Sementara: semua wake lewat gestur/charger.

---

## 1) KONEKSI (wireless ADB, tanpa root)
- HP & Mac **WAJIB satu WiFi/subnet** (`10.x.x.x (subnet LAN)`). Beda subnet (mis. HP di `192.168.100.x`) → `adb pair` gagal `protocol fault`.
- HP: Setelan → Opsi pengembang → **Proses debug nirkabel** → "Sambungkan dengan kode penyambungan" → dapat `IP:PORT` + kode 6-digit.
- Mac: `adb pair <ip>:<pairport> <kode>` → lalu `adb mdns services` auto-nemu port connect → `adb connect <ip>:<connectport>`.
- Port berubah tiap reboot; pairing tetap tersimpan.
- Tak ada secure lock (swipe only, `deviceLocked=0`) → `adb shell wm dismiss-keyguard` jalan.

## ⚠️ ColorOS HARDENING (beda dari Funtouch/Vivo!)
Untuk shell/adb (uid 2000) OPPO **MEMBLOKIR**:
- `settings put system/global ...` → SecurityException (WRITE_SETTINGS / WRITE_SECURE_SETTINGS)
- `cmd appops set ...` → SecurityException (MANAGE_APP_OPS_MODES via OplusAppOpsService)
- `pm disable-user ...` → balik ke "default"/enabled (tidak nempel)

**Yang JALAN via adb:** `pm uninstall -k --user 0`, `pm trim-caches`, `input tap/swipe/text/keyevent`, `screencap`, `dumpsys`, `settings get`.
→ **Konsekuensi:** teknik *neutralize* (appops) ala profil vivo-funtouch **TIDAK berlaku**. Semua tuning selain uninstall/cache **harus lewat UI automation** (screencap + input tap; koordinat = baca dari screenshot 900-lebar × 1.2 → panel 1080×2400).

---

## 2) YANG SUDAH DIKERJAKAN ✅

### A. Tombol power → dibypass
- **Gestur ketuk-2x + angkat untuk bangun** → AKTIF & terbukti jalan.
  - **Akar masalah kenapa awalnya mati:** Mode Hemat Daya ON + `low_power_sticky=1` → ColorOS menekan gestur wake. Fix: **Hemat Daya OFF** (via UI Baterai) **+ reboot** (firmware re-arm gestur saat siklus layar-mati bersih pasca-boot).
- **Matikan layar tanpa tombol:** (1) ikon **"Kunci Layar" 🔒** di home (com.coloros.onekeylockscreen); (2) **ketuk-2x area KOSONG** home → launcher setting "Ketuk dua kali untuk mengunci" = ON.
- Timeout layar **15 dtk → 2 menit** (via UI, `settings put` diblokir).
- Smart Sidebar (Baris Samping Cerdas) ON. *(Bola Bantuan melayang TIDAK tersedia di build ini.)*

### B. Debloat (17 paket, lihat `removed.txt`)
`pm uninstall -k --user 0`, DIVERIFIKASI dulu 0× dibuka + data kosong (usagestats + diskstats):
pictorial (iklan lockscreen 488MB), music, cloud, instant.platform, quicksearchbox, karaoke, omoji, portrait, operationManual, roaming, oppoex.afterservice, coloros.aftersalesservice, smartdrive, childrenspace, musiclink, accessory, colorfulengine.
- **Di-KEEP (terbukti dipakai):** `com.heytap.browser` (693× buka — browser aktif pengguna) & `com.heytap.market` (toko/update).
- **Gagal (dibiarkan):** `com.heytap.themestore` & `com.nearme.gamecenter` → `DELETE_FAILED_INTERNAL_ERROR` + disable juga ditolak. Iklannya ditangani via DNS + mute notif.
- Paket aktif: **390 → 373**. Coin Drama (coin.com.drama, app pihak-3) dihapus penuh.

### C. Anti-iklan
- **Private DNS = `dns.adguard.com`** (DoT) via UI → blok domain iklan/tracker di SEMUA app.
- Notif **App Market** & **Game Center** = OFF (via UI Notifikasi, karena appops diblokir).
- **Google -1 feed** (geser kiri) dihilangkan → app Google (`com.google.android.googlequicksearchbox`) **di-disable user** (enabled=3) lewat UI App Info pengguna sendiri. pengguna search via browser. (Komponen `DrawerOverlayService` tak bisa di-disable via adb → SecurityException.)
- Notif **promo Shopee** (channel Custom/Buyer/Seller) OFF; channel **Order/Alerts/Voice tetap ON**.
- Notif **TikTok** OFF semua (master toggle).

### D. Storage
- `pm trim-caches 128G` → **free 8.6GB → 16GB** (hapus ~7.3GB cache, tanpa hapus data).
- Pemakai besar (dibiarkan, konten asli): App Data 46GB (cache video TikTok/WA), Video 20GB, Foto 3.9GB.

### E. Home dirapikan
- Auto-fill ikon ON → ikon rapat tanpa celah → dari ~6 halaman jadi **2 halaman**.
- Folder dibuat (metode: multi-select edit mode → **"Buat folder"**): **Games**, **Medsos** (app sosial/video), **Belanja** (app belanja/transport/dompet).
- **Catatan metode folder:** `input draganddrop`/`motionevent` TIDAK bisa bikin folder (cuma reposition). Yang bisa: long-press area kosong → centang ikon → "Buat folder" → buka folder → tap nama → 8× `keyevent 67` → `input text` → checkmark keyboard → BACK.

### F. Performa
- Skala animasi jendela/transisi/animator **1x → 0,5x** (via Opsi Pengembang UI) → terasa ~2× lebih gegas.
- **Refresh rate: 60Hz = MAKS hardware.** Panel cuma 1 mode (`supportedModes [fps=60]`). 90/120Hz MUSTAHIL (itu Reno4 Pro). Jangan percaya app "booster FPS".
- Mode Hemat Daya OFF (biar tak throttle + biar gestur wake tetap hidup).

---

## 3) PENDING / OPSIONAL ⏭️
- ⚠️ **"Proses debug nirkabel" + USB debugging masih ON** (keamanan). Belum dimatikan agar mudah resume. Tanyakan ke user mau dimatikan atau tidak.
- Gabung **2 folder "Alat Bantuan" dobel** + "Folder" generik → perlu **hold-drag MANUAL** (remote tak bisa gabung folder existing).
- Opsional: **Tidur Adaptif** (layar nyala saat dilihat — pakai kamera depan), daftar **sidik jari**, **servis tombol power** (fix permanen), animasi **"Mati"/0x** (lebih instan).

---

## 4) FILE PROJECT INI
- `konteks-hp.txt` — persona/fakta device (format sama seperti vivo-V2108).
- `removed.txt` — 17 paket yang dihapus.
- `candidates.txt` — kandidat generic (Facebook/Netflix) — belum semua dihapus.
- `backup/` — snapshot paket (all / enabled / third) tgl 2026-10-24.
- `../../profiles/coloros.conf` — profil debloat ColorOS (brands: oppo realme oneplus) yang dibuat untuk HP ini.

**Pulihkan:** `./adb-kit.sh restore --all` (dari root folder CLEAN DEVICE), atau factory reset → balik 100%.
