ifneq ($(filter 90 180 270, $(strip $(SF_PRIMARY_DISPLAY_ORIENTATION))), )
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.surface_flinger.primary_display_orientation=ORIENTATION_$(SF_PRIMARY_DISPLAY_ORIENTATION) \
    debug.sf.ignore_hwc_physical_display_orientation=true
endif

PRODUCT_PACKAGES += \
    OverlayEnableDesktopMode

# TODO tvinput
#PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/../tv/permissions/privapp-permissions-tv-common.xml:system/etc/permissions/privapp-permissions-tv-common.xml

#PRODUCT_PACKAGES += \
#    TvProvider \
#    rkCamera2 \
#	PartnerSupportSampleTvInput \

PRODUCT_PRODUCT_PROPERTIES += \
	ro.tvinput.hdmiin.enable=true
