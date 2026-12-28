ui_print "**************************************************"
ui_print "*   Xiaomi Redmi Note 15 Pro 4G (charoite) Fixes *"
ui_print "*         Magic Mount GSI Fixes v3.0             *"
ui_print "**************************************************"

ui_print "- Setting permissions and SELinux contexts..."
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/system/bin/phh-on-boot.sh" 0 2000 0755 u:object_r:system_file:s0
set_perm "$MODPATH/system/vendor/bin/hw/android.hardware.lights-service.mediatek" 0 2000 0755 u:object_r:mtk_hal_light_exec:s0
set_perm "$MODPATH/system/vendor/bin/hw/android.hardware.biometrics.fingerprint-service.odm" 0 2000 0755 u:object_r:hal_fingerprint_default_exec:s0
set_perm "$MODPATH/system/vendor/lib64/libmifpext.so" 0 0 0644 u:object_r:vendor_file:s0
set_perm_recursive "$MODPATH/system/product/overlay" 0 0 0755 0644 u:object_r:system_file:s0

# Clean legacy v2 overlay workdir if present
rm -rf /data/adb/overlay_work
