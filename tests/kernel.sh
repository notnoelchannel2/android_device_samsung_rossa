#!/usr/bin/env bash
# From the Android root after repo sync. Keep these objects outside Android OUT_DIR.
set -euo pipefail
out=${1:?Pass a new output directory}
mkdir -p "$out"
out=$(cd "$out" && pwd)
if [[ -n $(ls -A "$out") ]]; then echo "Use an empty output directory" >&2; exit 1; fi
tool="$PWD/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/bin/arm-linux-androideabi-"
export ARCH=arm CROSS_COMPILE="$tool"
build_kernel() {
    make -C kernel/samsung/msm8916 O="$out" -j"${JOBS:-3}" \
        HOSTCFLAGS="-O2 -fcommon -std=gnu89" "$@"
}
build_kernel VARIANT_DEFCONFIG=msm8916_sec_rossa_eur_defconfig \
    SELINUX_DEFCONFIG=selinux_defconfig msm8916_sec_defconfig
build_kernel headers_install
build_kernel zImage
build_kernel dtbs
cc -O2 device/qcom/common/dtbtool/dtbtool.c -o "$out/dtbToolCM"
"$out/dtbToolCM" -o "$out/dt.img" -s 2048 -p "$out/scripts/dtc/" "$out/arch/arm/boot/dts/"
cp "$out/arch/arm/boot/zImage" "$out/zImage"
python3 "$(dirname "$0")/verify.py" "$out"
