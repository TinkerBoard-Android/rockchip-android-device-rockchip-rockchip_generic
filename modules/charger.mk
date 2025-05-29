# Allows healthd to boot directly from charger mode rather than initiating a reboot.
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
	ro.enable_boot_charger_mode=0

# Charger images
PRODUCT_PACKAGES += charger_res_images
