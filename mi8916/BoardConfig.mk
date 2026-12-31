#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

TARGET_DEVICE_PATH := device/xiaomi/mi89xx-mainline/mi8916

# Inherit from parent
include device/xiaomi/mi89xx-mainline/BoardConfig.mk

# A/B (non-AB device)
AB_OTA_UPDATER := false
BOARD_USES_RECOVERY_AS_BOOT := false
BOARD_USES_METADATA_PARTITION := false

# Boot parameters
BOARD_KERNEL_CMDLINE += \
    androidboot.hardware=mi8916

# Kernel - Linux 5.15 mainline (msm8916-mainline tag v5.15-msm8916)
TARGET_KERNEL_SOURCE := kernel/xiaomi/mi8916-mainline
TARGET_KERNEL_ARCH := arm64
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_TAGS_OFFSET := 0x01E00000
BOARD_MKBOOTIMG_ARGS := --header_version 2 --ramdisk_offset 0x02000000 --tags_offset 0x01E00000 --dtb_offset 0x01F00000

TARGET_KERNEL_CONFIG := \
    msm8916_defconfig \
    android-base.config \
    android-recommended.config \
    wt88047_los20.config

# Build only the wt88047 DTB so dtb.img contains a single DTB (lk2nd expects this for mainline DTBs)
TARGET_KERNEL_DTB := qcom/msm8916-wingtech-wt88047.dtb

# 5.15 kernel builds with clang + LLVM binutils without host gcc (LOS20 PATH is hermetic)
TARGET_KERNEL_CLANG_COMPILE := true
TARGET_KERNEL_LLVM_BINUTILS := true
TARGET_KERNEL_NO_GCC := true

# Kernel modules - installed to vendor (all built modules go into /vendor/lib/modules)
BOARD_VENDOR_KERNEL_MODULES_LOAD := \
    $(strip $(shell cat $(TARGET_DEVICE_PATH)/modprobe/modules.load.basic)) \
    $(strip $(shell cat $(TARGET_DEVICE_PATH)/modprobe/modules.load.drm)) \
    $(strip $(shell cat $(TARGET_DEVICE_PATH)/modprobe/modules.load.touchscreen))

BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD := \
    $(BOARD_VENDOR_KERNEL_MODULES_LOAD)

RECOVERY_KERNEL_MODULES := \
    $(strip $(shell cat $(TARGET_DEVICE_PATH)/modprobe/modules.include_dep.basic)) \
    $(strip $(shell cat $(TARGET_DEVICE_PATH)/modprobe/modules.include_dep.drm)) \
    $(BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD)
SYSTEM_KERNEL_MODULES := \
    $(strip $(shell cat $(TARGET_DEVICE_PATH)/modprobe/modules.include.system))

# Partition sizes for non-dynamic layout:
# physical userdata -> mounted as /system (large, for GSI)
# physical vendor   -> mounted as /vendor (pre-partitioned by user)
# physical system   -> mounted as /data (user data)
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_PARTITION_SIZE := 536870912
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648
BOARD_USERDATAIMAGE_PARTITION_SIZE := 536870912
BOARD_FLASH_BLOCK_SIZE := 131072

# OTA assert
TARGET_OTA_ASSERT_DEVICE := mi8916,wt88047,wt88047x

# Recovery
TARGET_RECOVERY_DENSITY := xhdpi
TARGET_RECOVERY_FSTAB := $(TARGET_DEVICE_PATH)/fstab/fstab.mi8916
BOARD_USE_CUSTOM_RECOVERY_FONT := \"roboto_15x24.h\"
