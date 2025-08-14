ifeq ($(strip $(BUILD_WITH_GOOGLE_MARKET)), true)
  ifeq ($(strip $(BUILD_WITH_GO_OPT)), true)
    PRODUCT_PACKAGES += RockchipOverlayNetworkStack_GMS_Go
  else
    PRODUCT_PACKAGES += RockchipOverlayNetworkStack_GMS
  endif
else
  PRODUCT_PACKAGES += \
    Chromium \
    Lightning \
    LiveWallpapersPicker \
    Music \
    PartnerBookmarksProvider \
    RKDeviceTest \
    RKUpdateService \
    RkExplorer \
    RkVideoPlayer \
    RockchipOverlayNetworkStack_AOSP \
    StressTest \
    WallpaperPicker
endif
