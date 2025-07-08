ifneq ($(strip $(BUILD_WITH_GOOGLE_MARKET)), true)
PRODUCT_PACKAGES += \
    Chromium \
    PartnerBookmarksProvider \

PRODUCT_PACKAGES += \
    RKDeviceTest \
    Lightning \
    LiveWallpapersPicker \
    RkVideoPlayer \
    RkExplorer \
    StressTest \
    RKUpdateService

PRODUCT_PACKAGES += \
    Music \
    WallpaperPicker

endif
