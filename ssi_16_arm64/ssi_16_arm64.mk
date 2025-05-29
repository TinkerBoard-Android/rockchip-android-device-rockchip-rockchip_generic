DEVICE_IS_64BIT_ONLY := true

# Add VNDK support for GRF Vendor API Freeze A14
PRODUCT_EXTRA_VNDK_VERSIONS := 34
 
# First lunching is A15, api_level is 35
PRODUCT_SHIPPING_API_LEVEL := 35

PRODUCT_CHARACTERISTICS := tablet

PRODUCT_NAME := ssi_16_arm64
PRODUCT_DEVICE := ssi_16_arm64
PRODUCT_BRAND := rockchip
PRODUCT_MODEL := SSI 16 on ARM64
PRODUCT_MANUFACTURER := rockchip

include $(wildcard device/rockchip/rockchip_generic/configs/*.mk)

$(call inherit-product, device/rockchip/rockchip_generic/ssi_16_arm64/device.mk)

PRODUCT_SOONG_DEFINED_SYSTEM_IMAGE := rockchip_shared_system_image
PRODUCT_USE_SOONG_NOTICE_XML := true
USE_SOONG_DEFINED_SYSTEM_IMAGE := true
