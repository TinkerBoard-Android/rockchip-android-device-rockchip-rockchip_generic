#
# Copyright 2021 Rockchip Limited
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Flash Lock Status reporting,
# GTS: com.google.android.gts.persistentdata.
# PersistentDataHostTest#testTestGetFlashLockState
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.oem_unlock_supported=1

# Add for function frp
ifeq ($(strip $(BUILD_WITH_GOOGLE_MARKET)), true)
# RKPD
PRODUCT_PRODUCT_PROPERTIES += \
    remote_provisioning.enable_rkpd=true \
    remote_provisioning.hostname=remoteprovisioning.googleapis.com

  ifeq ($(strip $(TARGET_BUILD_VARIANT)), user)
    ifneq ($(strip $(BUILD_WITH_GOOGLE_GMS_EXPRESS)),true)
      $(warning ****************************************)
      $(error Please note that all your apps MUST be able to get permissions, Otherwise android cannot boot!)
      $(warning After confirming your apps, please remove the above error line!)
      $(warning ****************************************)
    endif
  endif
  $(warning Please set client id with your own MADA ID!)
  TARGET_SYSTEM_PROP += vendor/rockchip/common/gms/gms.prop
  TMP_GMS_VAR := gms
  TMP_MAINLINE_VAR := mainline_modules
  ifeq ($(strip $(BUILD_WITH_GO_OPT)),true)
    # 2G A Go
    TMP_GMS_VAR := $(TMP_GMS_VAR)_go_2gb
    # Mainline partner build config - low RAM
    TMP_MAINLINE_VAR := $(TMP_MAINLINE_VAR)_low_ram
    MAINLINE_COMPRESS_APEX_ALL := false
  endif
  ifeq ($(strip $(BUILD_WITH_EEA)),true)
    BUILD_WITH_GOOGLE_MARKET_ALL := true
    TMP_GMS_VAR := $(TMP_GMS_VAR)_eea_$(BUILD_WITH_EEA_TYPE)
  endif
  ifneq ($(strip $(BUILD_WITH_GOOGLE_MARKET_ALL)), true)
    TMP_GMS_VAR := $(TMP_GMS_VAR)-mandatory
  endif # BUILD_WITH_GOOGLE_MARKET_ALL
  ifeq ($(DEVICE_IS_64BIT_ONLY), true)
    TMP_GMS_VAR := $(TMP_GMS_VAR)_64bit_only
  endif
  PRODUCT_PACKAGE_OVERLAYS += vendor/rockchip/common/gms/gms_overlay
  $(call inherit-product, vendor/gms_express/products/$(TMP_GMS_VAR).mk)
  $(call inherit-product, vendor/partner_modules/build/$(TMP_MAINLINE_VAR).mk)
  # add this for zerotouch warpper.
  #$(call inherit-product, vendor/rockchip/common/gms/zerotouch.mk)
#  $(call inherit-product, vendor/rockchip/common/gms/gms.mk)
endif

#GOOGLE EXPRESS PLUS CONFIGURATION
ifeq ($(strip $(BUILD_WITH_GOOGLE_GMS_EXPRESS)),true)
PRODUCT_COPY_FILES += \
    vendor/rockchip/common/gms-express.xml:system/etc/sysconfig/gms-express.xml

$(call inherit-product, vendor/gms_express/products/express_plus_configs.mk)
endif
