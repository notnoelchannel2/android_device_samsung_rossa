#!/usr/bin/env bash
# From the Android root after sync, using the LineageOS 14.1 build system.
set -eu
export CM_BUILD=rossa TARGET_PRODUCT=lineage_rossa TARGET_BUILD_VARIANT=userdebug TARGET_BUILD_TYPE=release
export CALLED_FROM_SETUP=true BUILD_SYSTEM=build/core
dumpvar() { make -f build/core/config.mk --no-print-directory "dumpvar-$1"; }
checkvar() {
    local actual
    actual=$(dumpvar "$1")
    echo "$1=$actual"
    [[ "$actual" == "$2" ]] || { echo "Expected $2" >&2; exit 1; }
}
checkvar TARGET_DEVICE rossa
checkvar PRODUCT_MODEL SM-G360F
checkvar TARGET_ARCH arm
checkvar TARGET_KERNEL_SOURCE kernel/samsung/msm8916
checkvar TARGET_KERNEL_CONFIG msm8916_sec_defconfig
checkvar TARGET_KERNEL_VARIANT_CONFIG msm8916_sec_rossa_eur_defconfig
checkvar BOARD_BOOTIMAGE_PARTITION_SIZE 13631488
checkvar BOARD_RECOVERYIMAGE_PARTITION_SIZE 15728640
checkvar BOARD_SYSTEMIMAGE_PARTITION_SIZE 1237319680
checkvar BOARD_USERDATAIMAGE_PARTITION_SIZE 5816430592
checkvar BOARD_CACHEIMAGE_PARTITION_SIZE 524288000
checkvar BOARD_KERNEL_TAGS_OFFSET 0x01E00000
files=$(dumpvar PRODUCT_COPY_FILES)
count=0
for item in $files; do
    case "$item" in
      device/*|vendor/samsung/*)
        test -f "${item%%:*}" || { echo "Missing $item" >&2; exit 1; }
        count=$((count+1));;
    esac
done
[[ "$files" == *"vendor/samsung/rossa/proprietary/lib/hw/camera.vendor.msm8916.so:"* ]]
echo "Verified $count device and vendor copy sources"
printf '%s\n' "$files" | python3 -c '
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
seen = {}
for item in sys.stdin.read().split():
    src, dest = item.split(":")[:2]
    if dest in seen and seen[dest] != src:
        raise SystemExit("Conflicting sources for " + dest)
    seen[dest] = src
    if not Path(src).is_file():
        raise SystemExit("Missing " + src)
    if src.endswith(".xml"):
        ET.parse(src)
print("Checked %d copy destinations and parsed their source XML files" % len(seen))
'
