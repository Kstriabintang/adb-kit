# CHECKPOINT: vivo V2344 (Y03t), Android 14, Funtouch/vos 5.0

Terakhir diperbarui: 18 Desember 2026.

**Ponsel pemakaian harian** (WhatsApp sekitar 9.800 kali dibuka, banyak aplikasi bank dan dompet).
RAM 3,8 GB, Unisoc ums9230, layar 720x1612, mendukung 60/90 Hz (sudah 90 Hz). Layar kunci memakai PIN.

## Yang dikerjakan

- Penghapusan **bertahap** (skrip `~/tools/android/a-batch.sh`), restart sungguhan lewat USB di tiap
  batch, otomatis dikembalikan bila ada crash proses sistem. Daftar: `~/tools/android/lists-v2344/`.
  - Batch v1: 21 paket dihapus, 5 dinetralkan (`removed.txt`, `neutralized.txt`). 0 crash.
  - Batch v2: majalah layar kunci dihapus, editor video dinetralkan. 0 crash.
  - Hasil: paket 357 menjadi 339.
- **Sengaja TIDAK disentuh** (dipakai atau berisiko): `com.vivo.browser` (browser utama),
  `com.vivo.appstore`, `com.vivo.imanager`, `com.yozo.vivo.office`, `com.vivo.gamecube`,
  `com.vivo.gamewatch` (mode game untuk Mobile Legends), `com.vivo.weather`.
- Iklan vivo dimatikan: `vivo_recommended_status=0`, `HAS_PUSH_NOTIFI_BOOT_APPSTORE=0`,
  `upload_apk_enable=0`, `setting_vivo_store_enhance=0`.
- Animasi 0, `ble_scan_always_enabled=0`, akses baca-notifikasi `com.vivo.pushservice` dicabut
  (kembali sendiri setelah restart di V21; cek ulang).
- Private DNS AdGuard aktif dan tervalidasi. **DNS pribadi diabaikan saat VPN menyala** (ada TurboVPN).
- Cache dibersihkan. Penyimpanan tetap **97%** (sisa sekitar 2 GB): ini masalah terbesar dan hanya
  bisa dibereskan dengan mengurangi aplikasi/berkas pengguna (belum ada keputusan).

## Catatan teknis

- Launcher vivo baru berjalan setelah layar dibuka kuncinya, jadi cek "launcher jalan" di layar
  kunci memberi alarm palsu. Skrip sudah diperbaiki.
- USB debugging sudah dipercaya, jadi pemulihan: `bash ~/tools/android/a52-pulihkan.sh`-gaya
  (`cmd package install-existing` untuk tiap paket di `removed.txt`).

## Temuan keamanan (belum ditindaklanjuti, keputusan pengguna)

- `com.royalplay.speedx8` (Higgs Domino X8 Speeder) dipasang dari luar Play Store.
- Aplikasi VPN gratis (TurboVPN) dan YouTube tiruan (`premium.gotube.adblock.utube`).
- Browser vivo boleh memasang APK. Patch keamanan Oktober 2026.
- Aplikasi bank dan dompet bisa menolak berjalan saat **Debugging USB/nirkabel** menyala:
  matikan setelah selesai.

## Yang tersisa untuk pengguna

1. Charger sungguhan (baterai tertahan di sekitar 12% lewat USB laptop).
2. Matikan Debugging USB dan nirkabel.
3. Putuskan aplikasi yang jarang dipakai (OVO 0 pemakaian, Pegadaian Digital 0 menit, Axis, BNI
   Wondr, GoTube) dan aplikasi berisiko di atas untuk mengosongkan penyimpanan.

## Keputusan 18 Desember 2026: hapus total (factory reset)

Pengguna memilih **menghapus semua isi HP tanpa cadangan** (WhatsApp, foto, video, game, seluruh
aplikasi dan akun), dan menyatakan HP itu miliknya, paham datanya tidak bisa dipulihkan, serta
punya sandi akun Google dan vivo. Alasan: bersih dari virus/malware/RAT/iklan dan penyimpanan lega.

- Hanya factory reset yang benar-benar menghapus semuanya. `adb` shell **tidak punya izin
  `MASTER_CLEAR`**, jadi reset harus dilakukan pengguna di HP:
  Setelan → Manajemen sistem → Cadangkan & Reset → Hapus semua data.
- **Baterai harus di atas 30% dan sebaiknya dicas** sebelum reset (tadi 14%): mati di tengah reset
  berisiko merusak.
- Sesudah reset akan diminta sandi akun Google terakhir dan akun vivo. Aplikasi bank/dompet
  perlu diaktifkan ulang (HP ini tanpa SIM di slot 1).
- Jangan pulihkan aplikasi dari cadangan lama: jangan pasang lagi Higgs Domino X8 Speeder, VPN
  gratis, dan YouTube tiruan. Pasang hanya dari Play Store.
- Reset juga mengembalikan semua bawaan vivo yang dihapus; bersihkan ulang dengan
  `a-batch.sh` dan daftar `~/tools/android/lists-v2344/`.
- Target penyimpanan 10% belum tentu tercapai: sistem dan aplikasi bawaan menempati ruang data.
  Diukur setelah reset.

## Pembersihan total lewat adb (bukan factory reset), 18 Desember 2026: SELESAI

Permintaan pengguna: hapus semuanya dari "backend", bukan reset. Dilakukan lewat adb (USB):

1. **49 aplikasi pihak ketiga dihapus beserta datanya** (`dihapus-total-2026-12-18.txt`): WhatsApp,
   Telegram, Instagram, Facebook, TikTok, semua game, semua aplikasi bank/dompet, VPN gratis,
   speeder Higgs Domino, YouTube tiruan. Disisakan 3 komponen Google sistem: `safetycore`,
   `contactkeys`, `verifier` (Play Protect).
2. **Penyimpanan internal dikosongkan** (DCIM, Pictures, Movies, Download, Documents, Music, dan
   Android/media, data, obb): 0 berkas tersisa.
3. **Data pribadi aplikasi sistem dikosongkan** (`pm clear`): galeri vivo, catatan, perekam suara,
   Chrome, browser vivo, kontak + riwayat panggilan, telepon, pesan, kalender, Google Foto,
   Gmail, YouTube, Files, aplikasi Google (riwayat pencarian), unduhan, MediaProvider. SMS kosong.
4. Verifikasi: tidak ada device admin, layanan aksesibilitas, VPN, proxy, atau akses-pemakaian.
   Semua aplikasi yang tersisa di `/data/app` berasal dari Play Store atau V-AppStore dan bawaan
   Google/vivo. Restart: SystemUI jalan, 0 crash.
5. **Ruang terpakai: 96% menjadi 22%** (sisa 39 GB dari 52 GB). Angka ini adalah dasar sistem
   dan aplikasi bawaan Google/vivo; 10% tidak tercapai tanpa menghapus komponen sistem.

**Yang TIDAK terhapus (butuh langkah pengguna di Setelan → Akun):** 9 akun Google, akun email
tambahan (Exchange/IMAP/POP3), akun vivo, dan data di cloud (Google Foto, cadangan WhatsApp di
Google Drive, akun Telegram/Instagram di server). Menghapus akun dari HP tidak menghapus datanya di cloud.

**V-AppStore memasang ulang bawaan** setelah restart: 4 paket (`widget.cleanspeed`, `widget.gallery`,
`game`, `magazine`) kembali dan dihapus lagi. Akses baca-notifikasi `vivo.pushservice` juga kembali
sendiri; dicabut lagi. Cek setelah tiap restart.

## Putaran 18 Desember 2026, malam: iklan browser, DNS, kelancaran

- **Browser vivo dan browser lama dihapus** (sumber iklan dan 3 notifikasi). Chrome kini browser utama;
  semua notifikasinya diblokir (`appops POST_NOTIFICATION ignore`) untuk mematikan web-push. V-AppStore,
  Tema, dan Website dikunci vivo, jadi hanya dinetralkan.
- **DNS iklan:** diuji 45 domain iklan. AdGuard dan ControlD sama (29 dari 40 terblokir), DNS Mullvad
  tidak bisa tersambung di jaringan ini. Tetap **AdGuard**. Iklan di dalam situs (satu domain dengan
  kontennya) dan iklan YouTube tidak bisa diblokir DNS.
- **Kelancaran:** beban rata-rata tinggi itu thread kernel Unisoc yang menunggu, bukan CPU. Launcher mulus di
  60 dan 90 Hz; Pengaturan lebih halus di **60 Hz** (0% frame patah, 13 ms vs 1,6% dan 16 ms di 90 Hz).
- **Refresh rate direset vivo ke 90 Hz setiap restart** (`peak_refresh_rate`). Agar permanen 60 Hz:
  Setelan → Tampilan → Kecepatan refresh → Standar.
- Sesudah restart: 0 crash, tidak ada bawaan yang kembali, tetapi akses baca-notifikasi `vivo.pushservice`
  kembali lagi (dicabut ulang).

## Checkpoint 18 Desember 2026, malam: layar depan, wallpaper, batch v3 dan v4 (SELESAI)

**Layar depan (peluncur vivo, `com.android.launcher3`)**
- Data peluncur direset (`pm clear com.android.launcher3`), lalu ditata ulang jadi **1 halaman**:
  bilah pencarian Google; baris 1: Google (folder), Play Store, Pengaturan, Kontak, Files;
  baris 2: Catatan, Jam, Cuaca, iManager; dock: Telepon, Pesan, Chrome, Album, Kamera.
- Ikon bawaan dilepas dari layar (Tema, vivo Store, Video, vivoCloud, Music, folder Aplikasi dan Game,
  V-Appstore). Menu "Hapus" pada ikon hanya melepas dari layar untuk aplikasi yang dikunci vivo;
  paket tidak berubah (diverifikasi dengan membandingkan `pm list packages` sebelum dan sesudah).
- Teknik adb: `input draganddrop x1 y1 x2 y2 ms` memindah ikon; lintas halaman dengan `input motionevent
  DOWN/MOVE/UP` (tahan 1 detik, seret ke tepi kiri, tunggu 1,8 detik); `uiautomator dump` untuk mencari tombol.
  Grid 5 kolom (x = 98, 228, 359, 490, 621), baris y = 170, 360, 550, 740, 930, 1124.

**Wallpaper**
- Wallpaper cyberpunk 1440x3224 digambar sendiri (HTML canvas, Chrome headless): langit ungu, matahari neon,
  siluet kota dengan jendela menyala, lantai grid cyan/magenta. Tidak ada aset berhak cipta.
- Cara pasang tanpa root: berkas di `/sdcard/Download`, lalu
  `am start --grant-read-uri-permission -a android.service.wallpaper.CROP_AND_SET_WALLPAPER
  -d content://media/external/images/media/<id> -t image/png -n com.android.wallpapercropper/.WallpaperCropActivity`
  dan ketuk "SETEL WALLPAPER". Tanpa `--grant-read-uri-permission` pemotong crash (SecurityException).
  `file://` ditolak, dan Album vivo meminta kata sandi brankas pribadi (tidak dilewati).

**Batch v3 (iklan, telemetri, personalisasi iklan): BATCH_OK**
- Dihapus: `com.vivo.nps`, `com.google.mainline.adservices`, `com.google.mainline.telemetry`,
  `com.google.android.ondevicepersonalization.services`, `com.google.android.federatedcompute`, `com.android.stk`.
- Dinetralkan (dikunci vivo): `com.vivo.pushservice`, `com.bbk.cloud`.

**Batch v4 (tidak berguna): BATCH_OK**
- Dihapus: `com.android.egg`, `htmlviewer`, `bips`, `printspooler`, `com.google.ar.core`, Android Auto
  (`projection.gearhead`), `apps.wellbeing`, `apps.restore`, `vivo.simplelauncher`, `vivo.smartmultiwindow`,
  `vivo.scanner`, `com.android.VideoPlayer`, `com.android.dynsystem`. Dinetralkan: `vivo.doubleinstance`.
- Setelah kedua batch: 265 paket (dari 357 awal), 0 crash, SystemUI hidup, RAM kosong sekitar 1,4 GB.

**Sengaja TIDAK dihapus:** keyboard `com.facemoji.lite.vivo` (satu-satunya keyboard teks; tanpa itu HP
tak bisa mengetik), cuaca, iManager, V-AppStore dan Tema (dikunci), paket uji layar sentuh, `com.vivo.card`.

**Setelan yang direset vivo setiap restart (pasang ulang):** `peak_refresh_rate` kembali 90 (set 60),
pushservice jadi pendengar notifikasi lagi (cabut). Permanen untuk refresh: Setelan, Tampilan,
Kecepatan refresh, Standar.

**Belum dikerjakan (di tangan pengguna):** hapus 9 akun Google dan akun email/vivo di Setelan, Akun;
matikan Debugging USB dan nirkabel; colok charger asli.
