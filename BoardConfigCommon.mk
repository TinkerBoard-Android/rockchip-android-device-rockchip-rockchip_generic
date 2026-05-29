# Skip building unused files.
ALLOW_MISSING_DEPENDENCIES=true
BUILD_BROKEN_USES_BUILD_COPY_HEADERS := true
BUILD_BROKEN_USES_BUILD_HOST_EXECUTABLE := true
BUILD_BROKEN_USES_BUILD_HOST_SHARED_LIBRARY := true
BUILD_BROKEN_USES_BUILD_HOST_STATIC_LIBRARY := true

# Abi support
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
 
TARGET_2ND_ARCH :=
TARGET_2ND_ARCH_VARIANT :=
TARGET_2ND_CPU_ABI :=
TARGET_2ND_CPU_ABI2 :=
TARGET_2ND_CPU_VARIANT :=
TARGET_2ND_CPU_VARIANT_RUNTIME :=

TARGET_SUPPORTS_64_BIT_APPS := true

# HACK for rockchip build plugins.
# Only useful for the entire large project, not needed for small SSI projects.
BUILD_BROKEN_PLUGIN_VALIDATION := \
    soong-rockchip_prebuilt \
    soong-operator \
    rkaiq_tool_server_soong-operator \
    soong-libcompositionengine \
    soong-libsurfaceflinger

# ONLY FOR GKI 5.10+
#PRODUCT_ENABLE_UFFD_GC := true

# The generic product target doesn't have any hardware-specific pieces.
TARGET_NO_BOOTLOADER := true
TARGET_NO_RECOVERY := true
TARGET_NO_KERNEL := true

# Hack for building empty vendor_boot image
BOARD_KERNEL_CMDLINE += 8250.nr_uarts=10
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)

BOARD_PREBUILT_BOOTIMAGE := \
    device/rockchip/rockchip_generic/prebuilts/boot-6.1.img

# 64 bit mediadrmserver
TARGET_ENABLE_MEDIADRM_64 := true

# Enable system property split for Treble
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED := true
PRODUCT_FULL_TREBLE_OVERRIDE := true

# TODO
# USE_OPENGL_RENDERER ?= true
# TARGET_DISABLE_TRIPLE_BUFFERING ?= false
# TARGET_RUNNING_WITHOUT_SYNC_FRAMEWORK ?= false
# BOARD_FLASH_BLOCK_SIZE := 131072
# TARGET_USES_MKE2FS := true
# BOARD_USES_GENERIC_AUDIO := true
# Audio: must using XML format for Treblized devices
# USE_XML_AUDIO_POLICY_CONF := 1

# TODO
# Puts odex files on system_other, as well as causing dex files not to get
# stripped from APKs.
# BOARD_USES_SYSTEM_OTHER_ODEX := true

# Bluetooth defines
# TODO(b/123695868): Remove the need for this
#BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := build/make/target/board/mainline_arm64/bluetooth

# system_ext partiton sepolicy
SYSTEM_CONPONENT_SEPOLICY_DIR ?= device/rockchip/sys_sepolicy
#SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS := $(SYSTEM_CONPONENT_SEPOLICY_DIR)/system_ext/public
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS :=  $(SYSTEM_CONPONENT_SEPOLICY_DIR)/system_ext/private

# Create /dtoverlay mount point for dtoverlay partition
BOARD_ROOT_EXTRA_FOLDERS += dtoverlay
