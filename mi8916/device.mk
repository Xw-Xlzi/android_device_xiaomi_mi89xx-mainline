#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

TARGET_DEVICE_PATH := device/xiaomi/mi89xx-mainline/mi8916

# SoC family for mainline/qcom-common
TARGET_QCOM_SOC_FAMILY := msm8916
TARGET_QCOM_SOC := msm8916

# Bringup flags
TARGET_SUPPORTS_SUSPEND := false
TARGET_HAS_VIBRATOR := false
TARGET_SUPPORTS_USB_ACCESSORY_MODE := false

# Avoid optional fragments that pull LOS21+ APEX packages
TARGET_AUDIO_HAL := default-hidl-los20
TARGET_AUDIO_POLICY := disabled-los20
TARGET_GRAPHICS_ALLOCATOR_HAL := minigbm-hidl
TARGET_GRAPHICS_COMPOSER_HAL := drm_hwcomposer-los20
TARGET_BLUETOOTH_HAL := default-hidl-los20
TARGET_GATEKEEPER_HAL := software-hidl-los20
TARGET_SECURITY_KEYMINT_HAL := default-hidl-los20
TARGET_POWER_HAL := default-hidl-los20
TARGET_MEMTRACK_HAL := disabled-los20
TARGET_VIBRATOR_HAL := disabled-los20
TARGET_USB_GADGET_HAL := disabled-los20
TARGET_USB_HAL := disabled-los20
TARGET_USB_INIT_SCRIPT := mainline
TARGET_LIGHT_HAL := aosp-example

# Inherit from mainline/qcom-common (only our known-safe flags above will match)
$(call inherit-product, device/xiaomi/mi89xx-mainline/device.mk)

# Pure 64-bit vendor + 64-bit primary userspace (32-bit apps disabled via core_64_bit_only in product mk)
PRODUCT_PACKAGES += \
    android.hardware.audio.service \
    android.hardware.audio@7.1-impl \
    android.hardware.audio.effect@7.0-impl \
    audio.primary.default \
    audio.r_submix.default \
    audio.usb.default \
    audio.bluetooth.default \
    android.hardware.bluetooth.audio@2.1-impl \
    android.hardware.bluetooth@1.1-service \
    android.hardware.bluetooth@1.1-service.btlinux \
    android.hardware.graphics.composer@2.4-service \
    hwcomposer.drm \
    gralloc.minigbm_msm \
    android.hardware.graphics.allocator@4.0-service.minigbm_msm \
    android.hardware.graphics.mapper@4.0-impl.minigbm_msm \
    android.hardware.power-service.example \
    android.hardware.gatekeeper@1.0-service.software \
    android.hardware.security.keymint-service \
    android.hardware.lights-service.example \
    android.hardware.health-service.example \
    android.hardware.health-service.example_recovery \
    charger_res_images_vendor \
    android.hardware.usb@1.0-service.basic \
    android.hardware.usb.gadget@1.2-service \
    android.hardware.drm@1.4-service.clearkey \
    set_device_prop

# Remove device/mainline default packages referencing AIDL/APEX or usbv2 that differ on LOS20
PRODUCT_PACKAGES := $(filter-out \
    com.android.hardware.% \
    android.hardware.bluetooth.audio-impl \
    android.hardware.drm@latest-service.clearkey \
    android.hardware.bluetooth-service.default \
    audio.usbv2.default \
    dlkm_loader \
    android.hardware.light-service.lineage \
    tinycap2 tinymix2 tinypcminfo2 tinyplay2 \
    suspend_blocker \
    ts_vkeys ts_vkeys_recovery, \
    $(PRODUCT_PACKAGES))

# VINTF fragments for audio/composer + FCM level 7 thermal HAL
PRODUCT_PACKAGES += \
    manifest_mainline_common_audio-hal_tinyhal.xml \
    manifest_mainline_common_graphics-composer-hal_drm_hwcomposer_libhardware.xml \
    android.hardware.thermal@2.0-service.mock \
    toolbox_vendor

# Graphics properties (minigbm + drm hwcomposer + Mesa freedreno)
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.hwcomposer=drm \
    ro.hardware.gralloc=minigbm_msm \
    ro.hardware.egl=mesa \
    ro.opengles.version=196608 \
    ro.vendor.qcom.soc.family=msm8916

# Touch virtual keys (soft keys) via our own keylayout + property map
PRODUCT_COPY_FILES += \
    $(TARGET_DEVICE_PATH)/input/ts_vkeys.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/Generic.kl

# Audio policy config for Android 13
PRODUCT_COPY_FILES += \
    frameworks/av/services/audiopolicy/config/audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/a2dp_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml \
    frameworks/av/services/audiopolicy/config/bluetooth_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth_audio_policy_configuration.xml \
    frameworks/av/media/libeffects/data/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml

# Boot animation
TARGET_BOOTANIMATION_HALF_RES := true
TARGET_SCREEN_HEIGHT := 1280
TARGET_SCREEN_WIDTH := 720

# Dalvik heap (1-2GB RAM device)
$(call inherit-product, frameworks/native/build/phone-xhdpi-1024-dalvik-heap.mk)

# Init & fstab
PRODUCT_PACKAGES += \
    fstab.mi8916 \
    fstab.mi8916.ramdisk \
    init.mi8916.rc \
    init.recovery.mi8916.rc \
    ueventd.mi8916.rc \
    modules.load.normal

# Firmware links (if symlink creation supported, skip for LOS20 - keep dir only)
# Overlays
DEVICE_PACKAGE_OVERLAYS += \
    $(TARGET_DEVICE_PATH)/overlays/overlay

# Non-dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := false

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(TARGET_DEVICE_PATH) \
    kernel/mainline/configs

# No OMX codecs on this device (silences core_64_bit_only warning)
TARGET_SUPPORTS_OMX_SERVICE := false

# Hardware video codec: MSM8916 Venus via v4l2_codec2 (Codec2 HIDL 1.2)
TARGET_MEDIA_C2_HAL := v4l2_codec2
