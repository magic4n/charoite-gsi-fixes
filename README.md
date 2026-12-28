# Xiaomi Redmi Note 15 Pro 4G (`charoite`) GSI Fixes v3.0

Pure **Magisk Magic Mount** module providing hardware adaptations for Generic System Images (GSI) on Xiaomi Redmi Note 15 Pro 4G (`charoite`) with HyperOS 3 vendor (EEA / Global).

## Supported Environments
- **Target Device:** Redmi Note 15 Pro 4G (`charoite`)
- **Stock Vendor Base:** HyperOS 3 (`OS3.0.304.0.WPFEUXM` / `OS3.0.304.0.WPFMIXM`)
- **System Images:** Android 16 & Android 17 GSIs (AOSP, LineageOS, Lunaris, Infinity-X, PixelExperience)
- **Root Solution:** Magisk 26+ / Magisk Canary (with Magic Mount)

## Features
- **Pure Magic Mount (no manual `mount --bind` / `overlayfs`):** Replaces vendor binaries and overlays via Magisk's native Magic Mount under `system/vendor/` and `system/product/overlay/`.
- **Optical UDFPS (`goodix_fod`) Auto-LHBM Fix:**
  - Creates `/dev/mi_display/disp_feature` (`502:0`, `0666 system:system`, `vendor_displayfeature_device`) in `post-fs-data.sh` before `displayfeature` and `vendor.fps_hal` start.
  - Patched `libmifpext.so` and `android.hardware.biometrics.fingerprint-service.odm` automatically synchronize `FodEngineCore::fingerprintConditionUpdate` on `enroll`, `authenticate`, `cancel`, and idle transitions so Local HBM only lights up during actual fingerprint operations.
- **Backlight Control (1–4095 range):** Patched AIDL lights binary prevents `SIGSEGV` on device init, bypasses inactive sysfs clone nodes, and writes directly to `/sys/class/leds/lcd-backlight/brightness`. Deletes conflicting `persist.sys.qcom-brightness`.
- **Refresh Rate & Anti-Flicker:** Disables SurfaceFlinger idle timeout (`debug.sf.set_idle_timer_ms=0`) and locks `120Hz` to prevent `30Hz` drop-down PWM flicker. Enables DC Dimming (`dc_status=1`).
- **Camera Cutout & Status Bar:** Framework and SystemUI RRO overlays for centered camera cutout and `36dp` status bar height.
- **Standard Android RKP Hostname:** Sets `remote_provisioning.hostname=remoteprovisioning.googleapis.com` in `system.prop`.
- **SELinux Enforcing & Proper Contexts:** `sepolicy.rule` + `customize.sh` set exact labels (`mtk_hal_light_exec`, `hal_fingerprint_default_exec`, `vendor_file`, `system_file`) on install.

## Installation
1. Download `charoite_fixes_module_v3.zip` from releases.
2. Flash the zip in Magisk Manager (or `magisk --install-module`).
3. Reboot device.

## Building
Run `build.ps1` / `build.bat` on Windows or package using standard zip tool:
```bash
zip -r charoite_fixes_module_v3.zip module.prop customize.sh post-fs-data.sh service.sh sepolicy.rule system.prop META-INF system
```

## Documentation
- English: `README.md`
- Russian: `README_RU.md`

## License
Apache 2.0 License. Developed by BootFox.
