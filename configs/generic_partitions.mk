# Also includes make_f2fs to support userdata parition in f2fs
# for some devices
TARGET_USERIMAGES_USE_F2FS := true

# Creates metadata partition mount point under root for
# the devices with metadata parition
BOARD_USES_METADATA_PARTITION := true
# Set this to create /cache mount point for non-A/B devices that mounts /cache.
# The partition size doesn't matter, just to make build pass.
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_PARTITION_SIZE := 16777216

# GKI
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608  #8M
BOARD_BOOTIMAGE_PARTITION_SIZE ?= 67108864
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE ?= 104857600

BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_BOOT_HEADER_VERSION := 4
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# Protected VM firmware, 1M
BOARD_PVMFWIMAGE_PARTITION_SIZE ?= 1048576

BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true

# System
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := $(ROCKCHIP_READ_ONLY_FILE_SYSTEM_TYPE)

# Setup a vendor image to let PRODUCT_VENDOR_PROPERTIES does not affect GSI
TARGET_COPY_OUT_VENDOR := vendor
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := $(ROCKCHIP_READ_ONLY_FILE_SYSTEM_TYPE)

# pKVM
PRODUCT_BUILD_PVMFW_IMAGE := true

# Skip building vendor/vendor_dlkm/odm_dlkm image
PRODUCT_BUILD_VENDOR_IMAGE := false
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := false
PRODUCT_BUILD_ODM_DLKM_IMAGE := false
