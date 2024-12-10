ROCKCHIP_GENERIC_MODULE_PATH := device/rockchip/rockchip_generic

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/window_extensions.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/audio.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/charger.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/debug.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/fs.mk)
#$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/gms.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/graphics.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/optimize.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/rockchip_apps.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/rootdir.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/vab.mk)

PRODUCT_AAPT_CONFIG := normal large xlarge mdpi hdpi tvdpi xhdpi xxhdpi
PRODUCT_AAPT_PREF_CONFIG :=
PRODUCT_AAPT_PREBUILT_DPI :=

DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += $(ROCKCHIP_GENERIC_MODULE_PATH)/manifests/frameworks_compatibility_matrix.xml

PRODUCT_PACKAGES += \
    RockchipPinnerService

# Filesystem management tools
PRODUCT_PACKAGES += \
	linker.vendor_ramdisk \
	tune2fs.vendor_ramdisk \
	resize2fs.vendor_ramdisk

#PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/wake_lock_filter.xml:system/etc/wake_lock_filter.xml \

	# Get the long list of APNs
#PRODUCT_COPY_FILES += vendor/rockchip/common/phone/etc/apns-full-conf.xml:system/etc/apns-conf.xml
#PRODUCT_COPY_FILES += vendor/rockchip/common/phone/etc/spn-conf.xml:system/etc/spn-conf.xml

#PRODUCT_PROPERTY_OVERRIDES += ro.rk.ethernet_settings=true
#PRODUCT_PROPERTY_OVERRIDES += ro.rk.hdmi_enable=true
#PRODUCT_PROPERTY_OVERRIDES += \
#    persist.sys.strictmode.visual=false \
#    persist.sys.zram_enabled=1 \

# For GRF 14
PRODUCT_PACKAGES += \
    hwservicemanager \
    android.hidl.memory@1.0-impl \
    android.hidl.allocator@1.0-service

# TODO check
#PRODUCT_PRODUCT_PROPERTIES += \
#   rt_retriever_enable=1
#   rt_vdec_fbc_min_stride=4096


# set defaut color saturation
#PRODUCT_PROPERTY_OVERRIDES += \
#    persist.sys.sf.color_saturation=1.0

PRODUCT_TAGS += dalvik.gc.type-precise

# TODO rk fwkservices
#PRODUCT_APEX_STANDALONE_SYSTEM_SERVER_JARS += com.rockchip.fwkservices:service-rockchip
#PRODUCT_ARTIFACT_PATH_REQUIREMENT_ALLOWED_LIST += \
    system/apex/com.rockchip.fwkservices.apex \
    system/framework/oat/arm64/apex@com.rockchip.fwkservices@javalib@service-rockchip.jar@classes.odex

#PRODUCT_PACKAGES += com.rockchip.fwkservices

PRODUCT_PACKAGES += ExactCalculator \
    SoundRecorder \
    wakeup-alarmalign-whitelist.xml \
    librockchipxxx

# TODO confirm HWC w/h GSI
# TARGET_SYSTEM_PROP += device/rockchip/common/build/rockchip/rksdk.prop

# TODO
# Go device use Launcher3QuickStepGo
PRODUCT_PACKAGES += Launcher3QuickStep

# PRODUCT_COPY_FILES += \
    device/rockchip/common/rk29-keypad.kl:system/usr/keylayout/rk29-keypad.kl \
	device/rockchip/common/ff680030_pwm.kl:system/usr/keylayout/ff680030_pwm.kl \
	device/rockchip/common/alarm_filter.xml:system/etc/alarm_filter.xml \
	device/rockchip/common/ff420030_pwm.kl:system/usr/keylayout/ff420030_pwm.kl

PRODUCT_PACKAGES += AvatarPicker

ifneq ($(strip $(BUILD_WITH_GOOGLE_GMS_EXPRESS)),true)
PRODUCT_PACKAGES += Music \
    WallpaperPicker
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/rockchip_apps.mk)
endif


ifneq (,$(filter userdebug eng,$(TARGET_BUILD_VARIANT)))
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.logd.kernel=1
PRODUCT_PACKAGES += \
    io \
    media-ctl \
    v4l2-ctl \

endif

# system_ext partiton sepolicy (system conponent)
SYSTEM_CONPONENT_SEPOLICY_DIR ?= device/rockchip/sys_sepolicy
#SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS := $(SYSTEM_CONPONENT_SEPOLICY_DIR)/system_ext/public
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS :=  $(SYSTEM_CONPONENT_SEPOLICY_DIR)/system_ext/private

# _base_mk_allowed_list :=

# _my_allowed_list := $(_base_mk_allowed_list)

# Check build artifacts
#_my_paths := \
#  $(TARGET_COPY_OUT_ROOT)/ \
#  $(TARGET_COPY_OUT_SYSTEM)/ \
#  $(TARGET_COPY_OUT_SYSTEM_DLKM)/ \
#  $(TARGET_COPY_OUT_SYSTEM_EXT)/ \
#  $(TARGET_COPY_OUT_PRODUCT)/ \

#$(call require-artifacts-in-path, $(_my_paths), $(_my_allowed_list))
