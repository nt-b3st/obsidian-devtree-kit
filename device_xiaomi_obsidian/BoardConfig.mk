#
# BoardConfig.mk pour Redmi Note 14 Pro 4G (obsidian)
# Basé sur le template xiaomi-mt6789-devs/android_device_xiaomi_yunluo (même SoC MT6789)
# Valeurs vérifiées par extraction directe du firmware stock OS2.0.213.0.VOFMIXM
#

DEVICE_PATH := device/xiaomi/obsidian
KERNEL_PATH := device/xiaomi/obsidian-kernel
CONFIGS_PATH := $(DEVICE_PATH)/configs

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := cortex-a76
TARGET_CPU_VARIANT_RUNTIME := cortex-a76

ZYGOTE_FORCE_64 := true
IGNORE_PREFER32_ON_DEVICE := true

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a55
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

# OTA
TARGET_OTA_ASSERT_DEVICE := obsidian

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := obsidian
TARGET_NO_BOOTLOADER := true

# Plateforme
BOARD_VENDOR := xiaomi
BOARD_HAS_MTK_HARDWARE := true
TARGET_BOARD_PLATFORM := mt6789

# Boot image - VERIFIE depuis boot.img/vendor_boot.img extraits
BOARD_BOOT_HEADER_VERSION := 4
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_RAMDISK_USE_LZ4 := true
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

# cmdline vérifié: androidboot.hardware=mt6789, extrait de vendor_boot.img
BOARD_KERNEL_CMDLINE += bootopt=64S3,32N2,64N2

BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x3fff8000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x26f08000
BOARD_KERNEL_TAGS_OFFSET := 0x07c88000
BOARD_DTB_OFFSET := 0x07c88000

BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)

# Kernel — 5.10.236, branche GKI android12-5.10 (KMI r9)
# Config exacte extraite via IKCONFIG: arch/arm64/configs/obsidian_defconfig
TARGET_NO_KERNEL_OVERRIDE := true
TARGET_KERNEL_SOURCE := device/xiaomi/obsidian-kernel/kernel-headers

LOCAL_KERNEL := $(KERNEL_PATH)/Image.gz
PRODUCT_COPY_FILES += \
    $(LOCAL_KERNEL):kernel

# DTB — extrait et validé (magic FDT correct, compatible = "mediatek,MT6789")
BOARD_PREBUILT_DTBIMAGE_DIR := $(KERNEL_PATH)/dtb

# Partitions dynamiques — VÉRIFIÉES via LP metadata extraite de super.img
# (parsing manuel du header liblp, geometry + partition table + extents)
BOARD_SUPER_PARTITION_SIZE := 8053063680
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_PARTITION_LIST := odm_dlkm product system system_ext vendor vendor_dlkm mi_ext
BOARD_MAIN_SIZE := 8042577920

# Tailles slot A réelles (bytes), utile pour le sizing des images de build :
#   odm_dlkm     348160        (0.3 MiB)
#   product      3113443328    (2969.2 MiB)
#   system       828862464     (790.5 MiB)
#   system_ext   735850496     (701.8 MiB)
#   vendor       907599872     (865.6 MiB)
#   vendor_dlkm  13033472      (12.4 MiB)
#   mi_ext       877543424     (836.9 MiB)
# Note: le slot B est vide (num_extents=0) — normal, non provisionné avant 1ère OTA.

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_USES_METADATA_PARTITION := true

# A/B - Virtual A/B confirmé (ro.virtual_ab.enabled=true, ro.virtual_ab.compression.enabled=true)
# Liste VÉRIFIÉE via la LP metadata de super.img — pas de partition "odm" séparée
# (seule odm_dlkm existe côté dynamique), mi_ext confirmé (spécifique Xiaomi/HyperOS).
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    system \
    system_ext \
    vendor \
    product \
    vendor_dlkm \
    odm_dlkm \
    mi_ext

BOARD_USES_RECOVERY_AS_BOOT := true
TARGET_NO_RECOVERY := true

# Filesystem
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_ODM := odm
BOARD_USES_VENDORIMAGE := true
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs

# Data — f2fs + fscrypt (aes-256-xts), vérifié dans fstab
TARGET_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_USES_METADATA_PARTITION := true
TARGET_FS_CONFIG_GEN := $(DEVICE_PATH)/config.fs

# Écran / recovery UI
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
RECOVERY_SDCARD_ON_DATA := true

# Empreinte sous écran (FOD) — vérifiée: location 447,2070 size 186x186
TARGET_USES_MTK_FOD := true

# Pas de BoardConfigCommon.mk partagé disponible pour l'instant (contrairement à yunluo
# qui a device/xiaomi/sm-common). A créer si un 2e device obsidian-like apparaît, sinon
# laisser ce BoardConfig.mk autonome.
