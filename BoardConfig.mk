# Set before partition.mk evaluates the common cache default.
DEVICE_CACHEIMAGE_PARTITION_SIZE := 524288000
include device/samsung/gprimelte-common/BoardConfigCommon.mk

LOCAL_PATH := device/samsung/rossa
TARGET_OTA_ASSERT_DEVICE := rossa,coreprimeltexx,rossaxx
TARGET_KERNEL_VARIANT_CONFIG := msm8916_sec_rossa_eur_defconfig
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1237319680
BOARD_USERDATAIMAGE_PARTITION_SIZE := 5816430592
TARGET_SYSTEM_PROP += $(LOCAL_PATH)/system.prop
# Single SKU. Keep the product identity instead of the G530 bootloader table.
TARGET_LIBINIT_MSM8916_DEFINES_FILE :=
PRODUCT_AAPT_PREF_CONFIG := hdpi
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(LOCAL_PATH)/bluetooth
