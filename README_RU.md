# Xiaomi Redmi Note 15 Pro 4G (`charoite`) — GSI Hardware Fixes v3.0

Чистый **Magisk Magic Mount** модуль с аппаратными фиксами для запуска Generic System Images (**GSI**) Android 16 и Android 17 (AOSP, LineageOS, PixelExperience, Lunaris, Infinity-X и др.) на базе стокового вендора HyperOS 3 (**EEA** `OS3.0.304.0.WPFEUXM` и **Global/MI** `OS3.0.304.0.WPFMIXM`).

---

## Основные возможности

* **Чистый Magic Mount (без ручных `mount --bind` и `overlayfs`):**
  * Все вендорные бинарники и `.so` лежат в `system/vendor/...`, RRO-оверлеи — в `system/product/overlay/...`.
  * Удалены устаревшие `charoite-lights.rc`, лишние `.so` из `system/lib64` и `/data/adb/overlay_work`.
* **Автоматический фикс оптического отпечатка (`goodix_fod`):**
  * В `post-fs-data.sh` до старта `displayfeature` и `vendor.fps_hal` создаётся нода `/dev/mi_display/disp_feature` (`502:0`, `0666 system:system`, `u:object_r:vendor_displayfeature_device:s0`), которую AOSP GSI не создаёт из-за отсутствия `subsystem mi_display` в `ueventd.rc`.
  * Пропатченные `libmifpext.so` и `android.hardware.biometrics.fingerprint-service.odm` автоматически вызывают `FodEngineCore::fingerprintConditionUpdate` на `enroll`, `authenticate`, `cancel` и переходах в idle — Local HBM загорается только при реальной работе сканера и не вспыхивает при обычных нажатиях на экран.
* **Аппаратная регулировка подсветки (1..4095):**
  * Устранено падение `android.hardware.lights-service.mediatek` в `SIGSEGV` при первой установке яркости.
  * Прямая запись в `/sys/class/leds/lcd-backlight/brightness` и линейное масштабирование `0..255` → `1..4095`.
  * Удаление конфликтующего `persist.sys.qcom-brightness`.
* **Фиксация частоты 120 Гц и DC Dimming:**
  * Отключение таймера простоя SurfaceFlinger (`debug.sf.set_idle_timer_ms = 0`) и фиксация `120.0` Гц без скачков в `30 Гц`.
  * Включение DC Dimming (`dc_status = 1`).
* **Камера и статус-бар (RRO Overlays):**
  * Центрированный вырез под фронтальную камеру (`cutout`) и высота статус-бара `36.0dp`.
* **Штатный Android RKP Hostname:**
  * В `system.prop` прописан `remote_provisioning.hostname=remoteprovisioning.googleapis.com`.
* **SELinux Enforcing и корректные контексты при установке:**
  * `sepolicy.rule` и `customize.sh` автоматически выставляют нужные владельцы, права и SELinux-контексты (`mtk_hal_light_exec`, `hal_fingerprint_default_exec`, `vendor_file`, `system_file`).

---

## Структура репозитория

```text
├── META-INF/com/google/android/
│   ├── update-binary
│   └── updater-script
├── system/
│   ├── bin/
│   │   └── phh-on-boot.sh
│   ├── product/overlay/
│   │   ├── treble-overlay-xiaomi-charoite.apk
│   │   └── treble-overlay-xiaomi-charoite-systemui.apk
│   └── vendor/
│       ├── bin/hw/
│       │   ├── android.hardware.biometrics.fingerprint-service.odm
│       │   └── android.hardware.lights-service.mediatek
│       └── lib64/
│           └── libmifpext.so
├── customize.sh
├── module.prop
├── post-fs-data.sh
├── sepolicy.rule
├── service.sh
├── system.prop
├── build.ps1 / build.bat
├── README.md
└── README_RU.md
```

---

## Техническое описание патчей

### 1. Lights HAL (`android.hardware.lights-service.mediatek`)
* **`0x4db4`:** `9F 02 04 6B` → `54 0D 00 34` (`cbz w20, 0x4f5c`) — прямой переход к подсветке дисплея при ID=0.
* **`0x52f8` / `0x52fc`:** множитель формулы `8190` → `4094` (шкала `1..4095`).
* **`0x539c`:** `E0 02 88 9A` → `E0 03 17 AA` (`mov x0, x23`) — запись в `/sys/class/leds/lcd-backlight/brightness`.

### 2. Оптический отпечаток (`libmifpext.so` + `fingerprint-service.odm`)
* **`libmifpext.so`:** расширен RX `PT_LOAD` (`0xa5a0` → `0xa7a0`), в `0x1a5a0` добавлены 4 хелпера синхронизации `FodEngineCore::fingerprintConditionUpdate`:
  * `copyAuthToken` (`enroll`) → `(1,1)` + `(4,1)` (`FP:1`)
  * `do_ext_handler_two(0)` (`authenticate`) → `(1,1)` + `(4,3)` (`FP:3`)
  * `do_ext_handler_two(2)` (`cancel`) → `(4,0)` + `(1,0)` (`FP:0`)
  * `setFodAuthState(0)` → `(4,0)` + `(1,0)` (`FP:0`)
* **`fingerprint-service.odm`:** на 3 точках выхода в idle (`0xbf7c`, `0xc0bc`, `0xbe24`) добавлен вызов `FodEngineCore::setFodAuthState(0)`.

---

## Установка

1. Скачайте релиз **`charoite_fixes_module_v3.zip`**.
2. Откройте **Magisk Manager** → **Модули** → **Установить из хранилища** (или `magisk --install-module`).
3. Перезагрузите устройство.

## Сборка из исходников

```powershell
.\build.ps1
```
или:
```bash
zip -r charoite_fixes_module_v3.zip module.prop customize.sh post-fs-data.sh service.sh sepolicy.rule system.prop META-INF system
```

## Лицензия
Apache 2.0 License. Автор: **BootFox**.
