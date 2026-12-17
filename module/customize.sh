SKIPUNZIP=0

# Pastikan arsitektur perangkat adalah arm64
if [ "$ARCH" != "arm64" ]; then
  abort "! Module ini hanya mendukung arsitektur arm64 (perangkat kamu: $ARCH)"
fi

ui_print "- Memasang Yasvara Integrity (Zygisk ARM64)..."

# Set permission default untuk semua file & folder di dalam module
set_perm_recursive "$MODPATH" 0 0 0755 0644

# Set permission khusus untuk binary rkp_ta
if [ -f "$MODPATH/system/bin/rkp_ta" ]; then
  set_perm "$MODPATH/system/bin/rkp_ta" 0 2000 0755 u:object_r:system_file:s0
  ui_print "  [+] rkp_ta permission diatur (0755)"
fi

# Set permission khusus untuk library JNI
if [ -f "$MODPATH/system/lib64/libyasvara_integrity_jni.so" ]; then
  set_perm "$MODPATH/system/lib64/libyasvara_integrity_jni.so" 0 0 0644 u:object_r:system_lib_file:s0
  ui_print "  [+] libyasvara_integrity_jni.so permission diatur (0644)"
fi

# Set permission untuk Zygisk library
if [ -f "$MODPATH/zygisk/arm64-v8a.so" ]; then
  set_perm "$MODPATH/zygisk/arm64-v8a.so" 0 0 0644 u:object_r:system_lib_file:s0
  ui_print "  [+] zygisk/arm64-v8a.so permission diatur (0644)"
fi

ui_print "- Selesai! Silakan reboot perangkat."
