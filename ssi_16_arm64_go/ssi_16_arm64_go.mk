include device/rockchip/rockchip_generic/configs/DynamicPartitions.mk

# Add VNDK support for GRF Vendor API Freeze A14
PRODUCT_EXTRA_VNDK_VERSIONS := 34
 
# First lunching is A16, api_level is 36
PRODUCT_SHIPPING_API_LEVEL := 36

PRODUCT_CHARACTERISTICS := tablet
PRODUCT_NAME := ssi_16_arm64_go
PRODUCT_DEVICE := ssi_16_arm64_go
PRODUCT_BRAND := rockchip
PRODUCT_MODEL := SSI 16 Go on ARM64
PRODUCT_MANUFACTURER := rockchip

$(call inherit-product, device/rockchip/rockchip_generic/ssi_16_arm64_go/device.mk)
