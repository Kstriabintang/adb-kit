#!/usr/bin/env bash
# Hapus satu batch paket, restart, cek crash; kembalikan otomatis bila ada crash sistem.
# Pakai: a-batch.sh <serial-usb> <nama-batch> <file-daftar> <folder-perangkat-di-adb-kit>
export PATH="$HOME/tools/android/platform-tools:$PATH" MSYS_NO_PATHCONV=1
S="$1"; NAME="$2"; LIST="$3"; DEV="$4"
D="$HOME/proyek/adb-kit/devices/$DEV"; OUT="$HOME/tools/android/scan-$DEV"; mkdir -p "$D" "$OUT"
adb -s "$S" get-state >/dev/null 2>&1 || { echo "perangkat $S tidak terhubung"; exit 1; }
sh_() { adb -s "$S" shell "$1" </dev/null 2>&1 | tr -d '\r'; }
BR="$OUT/$NAME.removed"; BN="$OUT/$NAME.neutralized"; : > "$BR"; : > "$BN"
NEVER=" com.coloros.weather.service com.coloros.weather2 com.vivo.weather com.vivo.browser com.vivo.appstore com.vivo.imanager com.vivo.gamecube com.vivo.gamewatch com.yozo.vivo.office "

echo "== [$NAME] hapus"
while read -r p; do
  p=$(echo "$p" | tr -d '\r '); [ -z "$p" ] && continue
  case "$NEVER" in *" $p "*) echo "DILEWATI (dilarang): $p"; continue;; esac
  sh_ "pm list packages $p" | grep -qx "package:$p" || continue
  out=$(sh_ "pm uninstall -k --user 0 $p" | head -1)
  case "$out" in
    *Success*) echo "$p" >> "$BR"; echo "  hapus  $p" ;;
    *)         sh_ "pm disable-user --user 0 $p" >/dev/null
               for op in POST_NOTIFICATION RUN_ANY_IN_BACKGROUND RUN_IN_BACKGROUND WAKE_LOCK START_FOREGROUND; do sh_ "cmd appops set $p $op ignore" >/dev/null; done
               sh_ "am set-standby-bucket $p restricted; am force-stop $p" >/dev/null
               echo "$p" >> "$BN"; echo "  netral $p ($out)" ;;
  esac
done < "$LIST"
echo "dihapus=$(wc -l < "$BR") dinetralkan=$(wc -l < "$BN")"

echo "== restart"
sh_ 'logcat -b crash -c; logcat -b main -c' >/dev/null
adb -s "$S" reboot
sleep 20
adb -s "$S" wait-for-device
for _ in $(seq 1 100); do [ "$(adb -s "$S" shell getprop sys.boot_completed </dev/null 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 3; done
sleep 80

echo "== cek setelah restart"
THIRD=$(sh_ 'pm list packages -3' | sed 's/package://')
CRASHP=$(sh_ 'logcat -d -b crash' | grep -oE "Process: [^,]+" | sed 's/Process: //' | sort | uniq -c)
SYSCRASH=$(echo "$CRASHP" | while read -r n p; do [ -z "$p" ] && continue; echo "$THIRD" | grep -qx "$p" || echo "$n $p"; done)
HOME_PKG=$(sh_ 'cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -1' | cut -d/ -f1)
echo "pid systemui=$(sh_ 'pidof com.android.systemui') launcher=$(sh_ "pidof $HOME_PKG") (baru jalan setelah kunci dibuka) phone=$(sh_ 'pidof com.android.phone')"
echo "crash total=$(sh_ 'logcat -d -b crash | grep -c "FATAL EXCEPTION"')"; [ -n "$SYSCRASH" ] && { echo "crash proses sistem:"; echo "$SYSCRASH"; }
sh_ 'logcat -d' | grep -E "Failed to find provider|ClassNotFoundException|ServiceNotFoundException" | grep -oE "(provider [A-Za-z0-9_.]+|com\.(vivo|bbk|android)[A-Za-z0-9_.]+)" | sort | uniq -c | sort -rn | head -6 > "$OUT/$NAME.warn"
echo "peringatan:"; cat "$OUT/$NAME.warn"
echo "paket aktif=$(sh_ 'pm list packages | wc -l')  $(sh_ 'grep MemAvailable /proc/meminfo')  baterai: $(sh_ 'dumpsys battery | grep level')"

BAD=0
[ -z "$(sh_ 'pidof com.android.systemui')" ] && BAD=1
[ -n "$SYSCRASH" ] && BAD=1
if [ "$BAD" = 1 ]; then
  echo "!! MASALAH: kembalikan batch $NAME"
  while read -r p; do [ -n "$p" ] && sh_ "cmd package install-existing $p" | head -1; done < "$BR"
  while read -r p; do [ -n "$p" ] && { sh_ "pm enable $p" | head -1
    for op in POST_NOTIFICATION RUN_ANY_IN_BACKGROUND RUN_IN_BACKGROUND WAKE_LOCK START_FOREGROUND; do sh_ "cmd appops set $p $op allow" >/dev/null; done; }; done < "$BN"
  echo "BATCH_GAGAL"; exit 2
fi
cat "$BR" >> "$D/removed.txt"; cat "$BN" >> "$D/neutralized.txt"
echo "BATCH_OK $NAME"
