ROCKCHIP_GENERIC_MODULE_PATH := device/rockchip/rockchip_generic

#ifneq ($(strip $(BUILD_WITH_GOOGLE_MARKET)), true)
#PRODUCT_SOONG_DEFINED_SYSTEM_IMAGE := rockchip_shared_system_image
#PRODUCT_USE_SOONG_NOTICE_XML := true
#USE_SOONG_DEFINED_SYSTEM_IMAGE := true
#endif

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/window_extensions.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/audio.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/avb.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/charger.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/debug.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/default_apps.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/fs.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/generic_product.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/gms.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/graphics.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/media.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/optimize.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/rootdir.mk)
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/vab.mk)

# pKVM
$(call inherit-product, packages/modules/Virtualization/apex/product_packages.mk)

PRODUCT_AAPT_CONFIG := normal large xlarge mdpi hdpi tvdpi xhdpi xxhdpi
PRODUCT_AAPT_PREF_CONFIG :=
PRODUCT_AAPT_PREBUILT_DPI :=

# TODO add this to product
PRODUCT_PACKAGES += \
    RockchipPinnerService

# Filesystem management tools, to build vendor_boot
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

# PRODUCT_INSTALL_DEBUG_POLICY_TO_SYSTEM_EXT := true
# PRODUCT_PACKAGES += system_ext_userdebug_plat_sepolicy.cil

# TODO check
#PRODUCT_PRODUCT_PROPERTIES += \
#   rt_retriever_enable=1
#   rt_vdec_fbc_min_stride=4096


# set defaut color saturation
#PRODUCT_PROPERTY_OVERRIDES += \
#    persist.sys.sf.color_saturation=1.0

PRODUCT_TAGS += dalvik.gc.type-precise

# TODO rk fwkservices
PRODUCT_APEX_STANDALONE_SYSTEM_SERVER_JARS += com.rockchip.fwkservices:service-rockchip
PRODUCT_ARTIFACT_PATH_REQUIREMENT_ALLOWED_LIST += \
    system/apex/com.rockchip.fwkservices.apex \
    system/framework/oat/arm64/apex@com.rockchip.fwkservices@javalib@service-rockchip.jar@classes.odex

PRODUCT_PACKAGES += com.rockchip.fwkservices

PRODUCT_PACKAGES += ExactCalculator \
    SoundRecorder \
    wakeup-alarmalign-whitelist.xml \
    librockchipxxx

TARGET_SYSTEM_PROP += $(ROCKCHIP_GENERIC_MODULE_PATH)/configs/rksdk.prop

ifeq ($(strip $(BUILD_WITH_GO_OPT)), true)
    PRODUCT_PACKAGES += Launcher3QuickStepGo
else
    PRODUCT_PACKAGES += Launcher3QuickStep
endif

# PRODUCT_COPY_FILES += \
    device/rockchip/common/rk29-keypad.kl:system/usr/keylayout/rk29-keypad.kl \
	device/rockchip/common/ff680030_pwm.kl:system/usr/keylayout/ff680030_pwm.kl \
	device/rockchip/common/alarm_filter.xml:system/etc/alarm_filter.xml \
	device/rockchip/common/ff420030_pwm.kl:system/usr/keylayout/ff420030_pwm.kl

PRODUCT_PACKAGES += AvatarPicker

ifneq (,$(filter userdebug eng,$(TARGET_BUILD_VARIANT)))
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.logd.kernel=1
PRODUCT_PACKAGES += \
    io \
    media-ctl \
    v4l2-ctl \
    busybox

endif

#for pc_mode
$(call inherit-product, $(ROCKCHIP_GENERIC_MODULE_PATH)/modules/pc_mode.mk)

# Include stats logging code in LMKD
TARGET_LMKD_STATS_LOG := true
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


# Include ASUS common apps (prebuilts)
-include device/asus/common/device.mk
