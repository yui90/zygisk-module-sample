#!/system/bin/sh
MODDIR=${0%/*}

# Tunggu sampai sistem selesai boot
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 2
done

# Jalankan rkp_ta di background jika file tersedia
if [ -x "/system/bin/rkp_ta" ]; then
  /system/bin/rkp_ta >/dev/null 2>&1 &
fi
