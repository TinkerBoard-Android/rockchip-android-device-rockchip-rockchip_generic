ifneq ($(strip $(BUILD_WITH_GOOGLE_MARKET)), true)
PRODUCT_PACKAGES += \
    Chromium \
    PartnerBookmarksProvider \

endif
