DEVICE_IS_64BIT_ONLY := true

# Add VNDK support for GRF Vendor API Freeze A14
PRODUCT_EXTRA_VNDK_VERSIONS := 34
 
# First lunching is A15, api_level is 35
PRODUCT_SHIPPING_API_LEVEL := 35

PRODUCT_CHARACTERISTICS := tablet

PRODUCT_NAME := ssi_15_arm64
PRODUCT_DEVICE := ssi_15_arm64
PRODUCT_BRAND := rockchip
PRODUCT_MODEL := SSI 15 on ARM64
PRODUCT_MANUFACTURER := rockchip

include $(wildcard device/rockchip/rockchip_generic/configs/*.mk)

$(call inherit-product, device/rockchip/rockchip_generic/ssi_15_arm64/device.mk)
