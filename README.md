# LineageOS 14.1 for Samsung Galaxy Core Prime LTE

**Experimental source port for the European SM-G360F (rossa) only.** The ARM kernel and both device trees compiled. Android product selection passed. A complete OTA and a hardware boot remain unverified. No file in this download should be flashed directly.

## Build from a clean checkout

Use a case-sensitive Linux filesystem, a 64-bit LineageOS 14.1 build environment with OpenJDK 8, Python 2.7 for the legacy Android scripts, Python 3 for current repo and validation, Git, GNU make, bc, flex, bison, zip, multilib and the usual Android Nougat host dependencies. Budget at least 150 GB free for sources and output. A legacy Linux build environment with GCC 7 or 8 avoids several host incompatibilities.

Run in Bash from an empty checkout. Use only this local manifest.

```bash
repo init -u https://github.com/LineageOS/android.git -b cm-14.1 --depth=1
mkdir -p .repo/local_manifests
curl -fL https://raw.githubusercontent.com/notnoelchannel2/android_device_samsung_rossa/cm-14.1-gprimeltexx/rossa.xml -o .repo/local_manifests/rossa.xml
repo sync -c -j4
PORT="$PWD/device/samsung/rossa"
bash "$PORT/tests/product.sh"
source build/envsetup.sh
lunch lineage_rossa-userdebug
make -j4 bacon
python3 "$PORT/tests/verify.py" --images out/target/product/rossa
```

All four port repositories use cm-14.1-gprimeltexx. The extra upstream dependencies are pinned. The kernel builds directly from source. No patch application is needed.

## Kernel-only build

From the same Android root after sync, run the following command with a new, empty output directory outside the source tree.

```bash
JOBS=3 bash "$PORT/tests/kernel.sh" "$HOME/rossa-kernel-out"
```

This builds the header set, zImage and DTBs, then packages dt.img with the Qualcomm tool. It uses the Android ARM GCC 4.9 prebuilt. WLAN and radio transport are built in. There is no separate modules target for this configuration. The test scripts check structure and load addresses. They cannot establish that the handset will boot.

## Port choices

* The device uses the gprimeltexx product structure and gprimelte-common board settings, media, NFC, camera wrapper support and radio shim. The LCD is set to 480 × 800 at 240 dpi. SM-G360F has its own identity and a single-SIM LTE/GSM configuration.
* The complete kernel in kernel/samsung/msm8916 is Galaxy-MSM8916 cm-14.1 with native MACH_ROSSA_EUR_OPEN selection. The EUR variant config, pin control, battery, camera and two board revisions come from the supplied NXTnet tree. The EUR camera include has its own name to keep the American variants separate. There is no patch step or second kernel. SOURCES.txt records the source revisions.
* The common ramdisk mounts apnhlos at /firmware and modem at /firmware-modem via fstab. It omits the inherited EFS deletion, orphan init imports, misc alias and CDMA-only settings. Boot and recovery pass the 0x01e00000 tags offset explicitly and retain the Samsung trailer. The default recovery is Lineage recovery. The optional TWRP and unrelated device projects are omitted.
* The device uses the rossa mixer, Wi-Fi calibration, NFC configuration and selected rossa camera and sensor binaries. The vendor tree exports a selected file list through rossa-vendor.mk. Galaxy-MSM8916 provides the shared runtime. The G530FZ RIL, QMI libraries, NFC binaries and audio calibration are provisional. Treat calling, emergency calling, audio, NFC and camera as unverified. Older vendor libraries may also require additional compatibility work.

## Before hardware testing

Confirm the exact model and partition layout in a working recovery. Back up boot, recovery, system, data and EFS off-device and keep matching stock firmware available. Never write an image to EFS or repartition the phone. The expected byte counts come from the supplied rossa sources. Confirm each block device on the handset before any installation.

| Partition | Bytes |
| --- | ---: |
| boot | 13,631,488 |
| recovery | 15,728,640 |
| system | 1,237,319,680 |
| userdata | 5,816,430,592 |
| cache | 524,288,000 |

```bash
adb shell getprop ro.bootloader
adb shell ls -l /dev/block/bootdevice/by-name
adb shell 'for p in boot recovery system userdata cache; do echo "$p"; blockdev --getsize64 /dev/block/bootdevice/by-name/$p; done'
```

If the hardware layout differs, stop. For a test boot, capture logcat and check that /firmware, /firmware-modem, /persist and /efs mount. Verify display, touch, charging and thermal behavior before testing radios. If Android fails before ADB starts, use recovery to collect /proc/last_kmsg or /sys/fs/pstore when available. Redact personal identifiers before sharing logs.
