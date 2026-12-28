#!/system/bin/sh
# Prevent GSI framework from misinterpreting backlight scale as qcom
resetprop --delete persist.sys.qcom-brightness 2>/dev/null || true

# Create /dev/mi_display/disp_feature before displayfeature & fps_hal start
if [ -r /sys/devices/virtual/mi_display/disp_feature/dev ]; then
    DEV=$(cat /sys/devices/virtual/mi_display/disp_feature/dev)
    MAJ=${DEV%:*}
    MIN=${DEV#*:}
    if [ -n "$MAJ" ] && [ -n "$MIN" ]; then
        mkdir -p /dev/mi_display
        chmod 0755 /dev/mi_display
        chcon u:object_r:device:s0 /dev/mi_display 2>/dev/null || true
        rm -f /dev/mi_display/disp_feature
        mknod /dev/mi_display/disp_feature c "$MAJ" "$MIN"
        chown system:system /dev/mi_display/disp_feature
        chmod 0666 /dev/mi_display/disp_feature
        chcon u:object_r:vendor_displayfeature_device:s0 /dev/mi_display/disp_feature 2>/dev/null || true
    fi
fi
