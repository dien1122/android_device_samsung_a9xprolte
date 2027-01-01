#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Standalone device tree for Samsung Galaxy A9 Pro 2016 (SM-A910F / a9xprolte)
# Based on Qualcomm Snapdragon 652 (MSM8976 / msm8952 platform)
#
# Reference kernel source:
#   https://github.com/Akipe/android_kernel_samsung_a9xprolte_SM-A910F_original_samsung
#   (Linux 3.10.84, firmware A910FUBS1CTK1)

DEVICE_PATH := device/samsung/a9xprolte

# Assert
TARGET_OTA_ASSERT_DEVICE := a9xprolte,a9xproltexx,SM-A910F

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Platform
TARGET_BOARD_PLATFORM := msm8952
TARGET_BOARD_PLATFORM_GPU := qcom-adreno510
TARGET_BOOTLOADER_BOARD_NAME := MSM8952
TARGET_NO_BOOTLOADER := true
BOARD_VENDOR := samsung
BOARD_USES_QCOM_HARDWARE := true

# Legacy bring-up compatibility flags (Android 13 / Tiramisu)
BUILD_BROKEN_USES_BUILD_COPY_HEADERS := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_MISSING_REQUIRED_MODULES := true
BUILD_BROKEN_ENFORCE_SYSPROP_OWNER := true
ALLOW_MISSING_DEPENDENCIES := true

# Kernel (verified from Akipe SM-A910F build_msm8976_kernel.sh & defconfig)
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_KERNEL_SEPARATED_DT := true
BOARD_KERNEL_CMDLINE := console=null androidboot.hardware=qcom msm_rtb.filter=0x237 ehci-hcd.park=3 androidboot.bootdevice=7824900.sdhci lpm_levels.sleep_disabled=1 earlyprintk
# TODO: Switch back to enforcing once SELinux policies are complete
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive
BOARD_MKBOOTIMG_ARGS := --ramdisk_offset 0x02000000 --tags_offset 0x01E00000
BOARD_CUSTOM_BOOTIMG := true
BOARD_CUSTOM_BOOTIMG_MK := hardware/samsung/mkbootimg.mk

TARGET_KERNEL_SOURCE := kernel/samsung/a9xprolte
# Samsung's kernel builds with base defconfig + variant defconfig:
#   msm8976_sec_defconfig + msm8976_sec_a9xprolte_sea_defconfig
# TODO: Merge both into a single a9xprolte_defconfig OR keep VARIANT_DEFCONFIG
TARGET_KERNEL_CONFIG := msm8976_sec_defconfig
TARGET_KERNEL_VARIANT_CONFIG := msm8976_sec_a9xprolte_sea_defconfig
TARGET_KERNEL_SELINUX_CONFIG := selinux_defconfig
TARGET_KERNEL_CLANG_COMPILE := false

# TODO: Verify exact SM-A910F partition sizes from the device:
#   adb shell "for p in /dev/block/bootdevice/by-name/*; do echo \"\$p \$(blockdev --getsize64 \$p)\"; done"
# Values below are placeholders that MUST be replaced with real SM-A910F byte sizes!
BOARD_FLASH_BLOCK_SIZE := 131072 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432       # TODO: verify (boot)
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432   # TODO: verify (recovery)
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200     # TODO: verify (cache)
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432    # TODO: verify (persist)
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4404019200   # TODO: verify (system)
BOARD_USERDATAIMAGE_PARTITION_SIZE := 26268905472 # TODO: verify (userdata)
TARGET_USERIMAGES_USE_EXT4 := true

# Filesystem & recovery
TARGET_FS_CONFIG_GEN := $(DEVICE_PATH)/config.fs
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.qcom

# Audio (SM-A910F uses MSM8X16_WCD codec + NXP speaker amp)
AUDIO_FEATURE_ENABLED_ANC_HEADSET := true
AUDIO_FEATURE_ENABLED_COMPRESS_VOIP := true
AUDIO_FEATURE_ENABLED_EXTN_FORMATS := true
AUDIO_FEATURE_ENABLED_FLUENCE := true
AUDIO_FEATURE_ENABLED_HFP := true
AUDIO_FEATURE_ENABLED_MULTI_VOICE_SESSIONS := true
AUDIO_FEATURE_ENABLED_PCM_OFFLOAD := true
AUDIO_FEATURE_ENABLED_PCM_OFFLOAD_24 := true
AUDIO_FEATURE_ENABLED_SND_MONITOR := true
AUDIO_USE_LL_AS_PRIMARY_OUTPUT := true
BOARD_USES_ALSA_AUDIO := true
TARGET_USES_QCOM_MM_AUDIO := true
USE_CUSTOM_AUDIO_POLICY := 1
USE_XML_AUDIO_POLICY_CONF := 1

# Bluetooth
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_QCOM := true
BOARD_HAS_QCA_BT_ROME := false
QCOM_BT_USE_BTNV := true
QCOM_BT_USE_SMD_TTY := true

# Camera (BU24219 OIS + external ISP/EEPROM — verify blobs from stock Oreo)
USE_DEVICE_SPECIFIC_CAMERA := true
TARGET_USES_MEDIA_EXTENSIONS := true
TARGET_PROCESS_SDK_VERSION_OVERRIDE := \
    /system/bin/cameraserver=23

# Display (S6E3FA3_AMS598KH01 FHD 1080x1920 Super AMOLED)
BOARD_USES_ADRENO := true
TARGET_CONTINUOUS_SPLASH_ENABLED := true
TARGET_USES_ION := true
TARGET_USES_OVERLAY := true
TARGET_USES_GRALLOC1 := true
TARGET_USES_HWC2 := true
USE_OPENGL_RENDERER := true
OVERRIDE_RS_DRIVER := libRSDriver_adreno.so

# Encryption (SM-A910F is non-Treble, launched on Android 6.0.1)
TARGET_HW_DISK_ENCRYPTION := true

# Fingerprint (VFS7XXX on SPI 4 — Synaptics/Validity sensor)
TARGET_SEC_FP_CALL_NOTIFY_ON_CANCEL := true
TARGET_SEC_FP_USES_PERCENTAGE_SAMPLES := true
TARGET_SEC_FP_CALL_CANCEL_ON_ENROLL_COMPLETION := true

# HIDL / VINTF
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/manifest.xml
PRODUCT_ENFORCE_VINTF_MANIFEST_OVERRIDE := true

# Init / Platform
ENABLE_CPUSETS := true
BOARD_CHARGER_ENABLE_SUSPEND := true
TARGET_PLATFORM_DEVICE_BASE := /devices/soc.0/
TARGET_USES_INTERACTION_BOOST := true
TARGET_PER_MGR_ENABLED := true
BOARD_USES_QC_TIME_SERVICES := true
# TODO: memfd_create is NOT yet backported in kernel 3.10.84 source; enable only after backporting
# TARGET_HAS_MEMFD_BACKPORT := true

# Keymaster
TARGET_PROVIDES_KEYMASTER := true

# NFC (SM-A910F uses Samsung SEC_NFC + ESE_P3, NOT NXP PN547)
# TODO: Enable once libnfc-sec blobs and HAL config are extracted
# BOARD_NFC_CHIPSET := sec

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Ramdisk symlinks/folders
BOARD_ROOT_EXTRA_FOLDERS := dsp efs firmware firmware-modem persist
BOARD_ROOT_EXTRA_SYMLINKS := \
    /data/tombstones:/tombstones

# RIL (Dual-SIM LTE)
ENABLE_VENDOR_RIL_SERVICE := true

# SELinux
# TODO: Verify exact sepolicy repo path present in your Evolution X 13 manifest
-include device/qcom/sepolicy-legacy/sepolicy.mk
BOARD_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/private

# Shims (TODO: populate based on missing symbols from stock Oreo blobs)
# TARGET_LD_SHIM_LIBS :=

# Wi-Fi (SM-A910F defconfig enables PRONTO_WLAN / WCN36xx built-in)
BOARD_HAS_QCOM_WLAN := true
BOARD_WLAN_DEVICE := qcwcn
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_FW_PATH_AP := "ap"
WIFI_DRIVER_FW_PATH_STA := "sta"
WIFI_DRIVER_FW_PATH_P2P := "p2p"
WPA_SUPPLICANT_VERSION := VER_0_8_X

# Inherit from proprietary vendor
-include vendor/samsung/a9xprolte/BoardConfigVendor.mk
