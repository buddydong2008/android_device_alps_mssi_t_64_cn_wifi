# BACKUP REPLACE FILE

# BACKUP REPLACE FILE

#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/alps/mssi_t_64_cn_wifi

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    vendor \
    vbmeta_system \
    product \
    vbmeta_vendor \
    boot \
    system
BOARD_USES_RECOVERY_AS_BOOT := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 := 
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# APEX
OVERRIDE_TARGET_FLATTEN_APEX := true

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := tb8786p1_64_k419
TARGET_NO_BOOTLOADER := true

# Display
TARGET_SCREEN_DENSITY := 180
# Set one of the following based on your target screen resolution:
TW_THEME := portrait_hdpi
TW_DEFAULT_LANGUAGE := zh_CN
# 背光：内核 /sys/class/leds/lcd-backlight，max_brightness 实测 2047
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_MAX_BRIGHTNESS := 2047
# Or alternatively:
# TARGET_SCREEN_WIDTH := 1080
# TARGET_SCREEN_HEIGHT := 1920

# Kernel
BOARD_BOOT_HEADER_VERSION := 2
BOARD_KERNEL_BASE := 0x40000000  # 必须与实机能启动的 k105 镜像一致：ka=0x40080000 / ra=0x47c80000 / ta=0x4bc80000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_KERNEL_RAMDISK_OFFSET := 0x07C00000
BOARD_KERNEL_TAGS_OFFSET := 0x0BC00000
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 buildvariant=user ramoops.mem_address=0x4d010000 ramoops.mem_size=0xe0000 ramoops.pmsg_size=0x10000 ramoops.console_size=0x40000 console=tty0 legit_boot=1
BOARD_KERNEL_PAGESIZE := 2048
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
TARGET_KERNEL_CONFIG := mssi_t_64_cn_wifi_defconfig
TARGET_KERNEL_SOURCE := kernel/alps/mssi_t_64_cn_wifi

# Kernel - prebuilt
TARGET_FORCE_PREBUILT_KERNEL := true
ifeq ($(TARGET_FORCE_PREBUILT_KERNEL),true)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilts/kernel
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilts/dtb.img
BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)
BOARD_INCLUDE_DTB_IN_BOOTIMG := 
endif

# Partitions
BOARD_FLASH_BLOCK_SIZE := 131072 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 98566144  # 94 MiB：本机 boot 分区已扩容，实测 blockdev --getsize64 两槽均 98566144
BOARD_SUPER_PARTITION_SIZE := 9126805504 # TODO: Fix hardcoded value
BOARD_SUPER_PARTITION_GROUPS := alps_dynamic_partitions
BOARD_ALPS_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    vendor \
    product \
    system
BOARD_ALPS_DYNAMIC_PARTITIONS_SIZE := 9122611200 # TODO: Fix hardcoded value

# Platform
TARGET_BOARD_PLATFORM := mt6768

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/product.prop
#TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/system_ext.prop
#TARGET_SYSTEM_DLKM_PROP += $(DEVICE_PATH)/system_dlkm.prop
#TARGET_ODM_PROP += $(DEVICE_PATH)/odm.prop
#TARGET_ODM_DLKM_PROP += $(DEVICE_PATH)/odm_dlkm.prop
#TARGET_VENDOR_DLKM_PROP += $(DEVICE_PATH)/vendor_dlkm.prop

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.mt8786
TARGET_RECOVERY_PIXEL_FORMAT := BGRA_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Security patch level
VENDOR_SECURITY_PATCH := 2023-07-05

# Verified Boot
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

# VINTF
DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/manifest.xml

# enable log
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true

# include resetprop
TW_INCLUDE_RESETPROP := true

#add fix for mediatek according to gemini(not reliable?)
# 强制指定 vendor 输出为真实目录
TARGET_COPY_OUT_VENDOR := vendor

# 声明 vendor 分区的文件系统格式（如果有的话，通常为 ext4 或 erofs）
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

# --- FBE 数据解密核心开关 ---
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
BOARD_USES_METADATA_PARTITION := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2

# 如果遇到编译 keymaster 相关报错，可以取消下面这行的注释
PLATFORM_SECURITY_PATCH := 2099-12-31

#try use lzma to reduce size
LZMA_RAMDISK_TARGETS := boot

# --- TWRP 极限瘦身套餐 ---
# 剔除多国语言，只保留英文（测试能开机解密后，再考虑加回中文）
# 禁用鼠标支持（平板触摸能用即可，不需要鼠标）
# TW_NO_MOUSE := true   # K107: 恢复 USB 鼠标（内核 USB_HID=y）
# 禁用 NTFS 和 exFAT 格式的 U盘支持（能省出大量驱动空间）
TW_INCLUDE_NTFS_3G := false
# TW_NO_EXFAT_FUSE := true   # K107: 内核 exfat=y，改用内核原生 exFAT
# TW_NO_EXFAT := true
# 禁用内置的 Python 和 Nano 编辑器
TW_EXCLUDE_PYTHON := true
# 使用体积更小的 toybox 替代臃肿工具
TW_USE_TOOLBOX := true

# 如果遇到编译 keymaster 相关报错，可以取消下面这行的注释
PLATFORM_SECURITY_PATCH := 2099-12-31

TW_EXTRA_LANGUAGES := true

# K109: expose super logical partitions in backup/mount
TW_INCLUDE_LOGICAL := true
