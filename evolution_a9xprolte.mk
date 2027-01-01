#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from a9xprolte device
$(call inherit-product, device/samsung/a9xprolte/device.mk)

# Inherit common ROM configuration.
# Note: Evolution-X/manifest (branch tiramisu) references vendor/lineage.
# If you use an archived Evolution-X 7.x manifest that provides vendor/aosp instead,
# change this path to: vendor/aosp/config/common_full_phone.mk
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Evolution X flags (verify exact flag names for your Evolution X 7.x tree)
TARGET_BOOT_ANIMATION_RES := 1080
TARGET_GAPPS_ARCH := arm64
WITH_GMS := false
# EVO_BUILD_TYPE := Unofficial

# Device identifier. This must come after all inclusions.
PRODUCT_DEVICE := a9xprolte
PRODUCT_NAME := evolution_a9xprolte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-A910F
PRODUCT_MANUFACTURER := samsung

PRODUCT_GMS_CLIENTID_BASE := android-samsung

# TODO: Replace with exact fingerprint/description from your stock SM-A910F Android 8.0 build.prop
# (e.g., from firmware A910FUBS1CTK1 or A910FXXU1CZB2)
PRODUCT_BUILD_PROP_OVERRIDES += \
    PRODUCT_NAME=a9xproltexx \
    PRIVATE_BUILD_DESC="a9xproltexx-user 8.0.0 R16NW A910FUBS1CTK1 release-keys"

BUILD_FINGERPRINT := "samsung/a9xproltexx/a9xprolte:8.0.0/R16NW/A910FUBS1CTK1:user/release-keys"
