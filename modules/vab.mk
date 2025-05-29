AB_OTA_UPDATER := true
TARGET_NO_RECOVERY := true
BOARD_USES_RECOVERY_AS_BOOT :=

PRODUCT_PACKAGES += \
    update_engine \
    update_verifier \
    cppreopts.sh \
    update_engine_sideload \
    sg_write_buffer \
    f2fs_io \
    check_f2fs \
    update_engine_client \
    otapreopt_script \
    bootctl \
    recovery-refresh

AB_OTA_PARTITIONS := \
    boot

#    uboot \
#    system  \
#    system_ext \
#    vendor  \
#    odm \
#    dtbo \
#    vbmeta \
#    system_dlkm \
#    vendor_dlkm \
#    odm_dlkm \
#    product
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/android_t_baseline.mk)
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := gz

# A/B OTA dexopt update_engine hookup
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true
