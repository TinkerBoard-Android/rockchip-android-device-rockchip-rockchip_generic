#
# Copyright 2024 Rockchip Limited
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

ifeq ($(strip $(BUILD_WITH_GOOGLE_MARKET)), true)
# RKPD
PRODUCT_PRODUCT_PROPERTIES += \
    remote_provisioning.enable_rkpd=true \
    remote_provisioning.tee.rkp_only=true \
    remote_provisioning.hostname=remoteprovisioning.googleapis.com

# Enable Quick Start Flow in Setup Wizard
PRODUCT_PRODUCT_PROPERTIES += \
    setupwizard.feature.enable_quick_start_flow=true

PRODUCT_SYSTEM_PROPERTIES += \
    ro.base_build=noah \
    ro.com.google.clientidbase=$(PRODUCT_MADA_CLIENT_ID)

$(warning Final select $(PRODUCT_SELECTED_GMS_VAR) and $(PRODUCT_SELECTED_MAINLINE_VAR) with $(PRODUCT_MADA_CLIENT_ID))

# Base gms bundle
$(call inherit-product, vendor/gms_express/products/$(PRODUCT_SELECTED_GMS_VAR).mk)

MAINLINE_INCLUDE_ALL_OPTIONAL_MODULES := true
# Mainline modules
$(call inherit-product, vendor/partner_modules/build/$(PRODUCT_SELECTED_MAINLINE_VAR).mk)
# add this for zerotouch warpper.
  #$(call inherit-product, vendor/rockchip/common/gms/zerotouch.mk)
#  $(call inherit-product, vendor/rockchip/common/gms/gms.mk)
#  PRODUCT_PACKAGE_OVERLAYS += vendor/rockchip/common/gms/gms_overlay

#GOOGLE EXPRESS PLUS CONFIGURATION
ifeq ($(strip $(BUILD_WITH_GOOGLE_GMS_EXPRESS)), true)
$(call inherit-product, vendor/gms_express/products/express_plus_configs.mk)
else
ifeq ($(strip $(TARGET_BUILD_VARIANT)), user)
$(warning ****************************************)
$(error Please note that all your apps MUST be able to get permissions, Otherwise android cannot boot!)
$(warning After confirming your apps, please remove the above error line!)
$(warning ****************************************)
endif # TARGET_BUILD_VARIANT
endif # BUILD_WITH_GOOGLE_GMS_EXPRESS

endif # BUILD_WITH_GOOGLE_MARKET
