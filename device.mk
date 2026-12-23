$(call inherit-product, vendor/samsung/rossa/rossa-vendor.mk)
$(call inherit-product, device/samsung/msm8916-common/msm8916.mk)
$(call inherit-product, vendor/samsung/gprimelte-common/gprimelte-common-vendor.mk)
$(call inherit-product, frameworks/native/build/phone-xhdpi-1024-dalvik-heap.mk)

LOCAL_PATH := device/samsung/gprimelte-common
DEVICE_PACKAGE_OVERLAYS += device/samsung/rossa/overlay $(LOCAL_PATH)/overlay
include $(LOCAL_PATH)/product/camera.mk
include $(LOCAL_PATH)/product/doze.mk
include $(LOCAL_PATH)/product/nfc.mk
include $(LOCAL_PATH)/product/qcom-media.mk
include $(LOCAL_PATH)/product/ril.mk

PRODUCT_PROPERTY_OVERRIDES += \
    telephony.lteOnCdmaDevice=0 \
    telephony.lteOnGsmDevice=1 \
    persist.radio.lte_vrte_ltd=1 \
    ro.telephony.default_network=9

LOCAL_PATH := device/samsung/rossa
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:system/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.audio.low_latency.xml:system/etc/permissions/android.hardware.audio.low_latency.xml \
    $(LOCAL_PATH)/configs/mixer_paths.xml:system/etc/mixer_paths.xml

# NFC configs
PRODUCT_COPY_FILES += \
	$(LOCAL_PATH)/configs/nfc/nfcee_access.xml:system/etc/nfcee_access.xml \
	$(LOCAL_PATH)/configs/nfc/libnfc-sec-hal.conf:system/etc/libnfc-sec-hal.conf \
	$(LOCAL_PATH)/configs/nfc/libnfc-sec.conf:system/etc/libnfc-brcm.conf
