#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit some common TWRP stuff.
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit from TB710FU device
$(call inherit-product, device/lenovo/TB710FU/device.mk)

PRODUCT_DEVICE := TB710FU
PRODUCT_NAME := twrp_TB710FU
PRODUCT_BRAND := Lenovo
PRODUCT_MODEL := TB710FU
PRODUCT_MANUFACTURER := LENOVO

PRODUCT_GMS_CLIENTID_BASE := android-lenovo
