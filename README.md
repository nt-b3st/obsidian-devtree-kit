# Starter Kit — obsidian (Redmi Note 14 Pro 4G)

Initial kit for TWRP/OrangeFox + LineageOS porting, built by directly
extracting the stock fastboot firmware **OS2.0.213.0.VOFMIXM** (HyperOS 2,
`obsidian` branch).

⚠️ **This is not a compilable kernel/device tree as-is.** It's a verified
starting point: the data below was extracted and confirmed directly from
`boot.img` / `vendor_boot.img` / `dtbo.img`, not guessed. A developer still
needs to write device-specific drivers, merge proprietary blobs, and
compile/test on real hardware.

## What's VERIFIED (extracted directly from the firmware)

| Item | Value | Source |
|---|---|---|
| Codename | `obsidian` | build.prop (obsidian section) |
| SoC | **MT6789** | dtb compatible + androidboot.hardware |
| Fingerprint | `Redmi/obsidian/obsidian:12/SP1A.210812.016/OS2.0.213.0.VOFMIXM:user/release-keys` | build.prop |
| Kernel | **5.10.236**, GKI branch `android12-5.10` (KMI r9), clang 12.0.5, built 07/07/2025 | "Linux version" string in decompressed kernel |
| Security patch | 2026-02-01 | build.prop |
| Boot header | v4, page 4096, cmdline `bootopt=64S3,32N2,64N2` | parsed vendor_boot.img |
| Partitions | A/B, **Virtual A/B** (VABC active), dynamic partitions, no dedicated recovery partition | fstab.mt6789 + build.prop |
| Data | f2fs, fscrypt aes-256-xts | fstab.mt6789 |
| PMIC | MT6375 (charging/USB-C/TCPC) | dtb compatible |
| Display | OLED, under-display fingerprint (FOD), 186×186 zone @ (447,2070) | build.prop |
| Full kernel config | 6726 lines | IKCONFIG extracted from the kernel binary |
| super size | **8,053,063,680 B (7.50 GiB)** | LP metadata extracted from super.img |
| Dynamic partitions | odm_dlkm, product, system, system_ext, vendor, vendor_dlkm, mi_ext | LP metadata (see `extracted_evidence/super_lp_metadata.md`) |
| **vendor.img** | **907,599,872 B, 4086 files extracted** | real content extracted (erofs) |
| **vendor_dlkm.img** | **204 kernel .ko modules extracted** | real content extracted (erofs) |
| Cameras | Samsung S5KHP3 (main), GC08A8 + SC202CS (ultra-wide/macro), OV32D40 (front) | vendor camera libs |
| Touch | Goodix GT9886/GT9896S, FocalTech, Novatek (3 families) | vendor firmware files |
| NFC | NXP SN100U + Thales/TMS (dual support) | vendor configs |
| Fingerprint | Goodix, under-display (FOD) | apk + DTB zone |

## Important discovery: "missi" = Mi Shared System Image

The extracted `ro.system.build.fingerprint` reveals the codename **`missi`**,
not `obsidian`:
```
Xiaomi/missi/missi:15/AP3A.240905.015.A2/OS2.0.213.0.VOFMIXM:user/release-keys
```
"missi" stands for **Mi Shared System Image** — the generic system Xiaomi
uses across **its entire lineup** (Xiaomi 15, Redmi K80 Ultra, tablets, etc.
all share the same `missi-user` build). This also confirms the real OS is
**Android 15** (SDK 35), despite the vendor partition being frozen at API 31
(standard VNDK freeze).

**Practical implication**: `system.img` has little device-specific porting
value — it's near-pure AOSP, replaced entirely by a custom ROM anyway. Useful
work concentrates on **`vendor`** (done) and, optionally, **`product`**
(Xiaomi apps/overlays, non-critical for booting).

## Final confirmation of the canonical fingerprint

The `product.build.fingerprint` confirms the full official name:
```
Xiaomi/obsidian/missi:15/AP3A.240905.015.A2/OS2.0.213.0.VOFMIXM:user/release-keys
```
`obsidian` = `ro.product.name` (TARGET_PRODUCT), `missi` = shared system.
Xiaomi also exposes its own official A/B OTA partition list:
`ro.product.ab_ota_partitions=boot,product,system,system_ext,vendor`
(cross-check against the broader list used in `BoardConfig.mk`, which adds
dtbo/vbmeta/vendor_dlkm/odm_dlkm/mi_ext as a precaution — Xiaomi's list may
be intentionally simplified).

## Confirmed variant: obsidian_global

`ro.product.mod_device=obsidian_global` (found in `mi_ext/etc/build.prop`)
confirms this is the **Global** firmware (not China/India). Useful for
`TARGET_PRODUCT` naming in the device tree if multiple regional variants
exist.

Another notable point: `mi_ext` is not a self-contained file set — its
content mirrors the structure of `product/`, `system/`, and `system_ext/`
(e.g. `mi_ext/product/app/...`). It's a HyperOS overlay merged at boot with
the corresponding partitions (a Xiaomi-specific mechanism for regional
customization independent of main OTA updates).

## Progress toward a full ROM — COMPLETE

- ✅ **vendor** — 3505 files (`proprietary-files-vendor.txt`)
- ✅ **vendor_dlkm** — 204 kernel modules (`proprietary-files-vendor_dlkm.txt`)
- ✅ **system** — identified as `missi` (Mi Shared System Image, generic, no blobs to extract)
- ✅ **product** — 1200 files (`proprietary-files-product.txt`)
- ✅ **system_ext** — 1970 files (`proprietary-files-system_ext.txt`)
- ✅ **mi_ext** — 115 files, regional overlay (`proprietary-files-mi_ext.txt`)

All firmware partitions have been identified and cataloged. The kit now
covers everything extractable from the stock fastboot firmware, without
physical access to the phone.

## Kit contents

```
kernel_xiaomi_obsidian/
  arch/arm64/configs/obsidian_defconfig   <- EXACT extracted kernel config (IKCONFIG)
  Image.gz                                 <- stock kernel binary (gzip), functional

device_xiaomi_obsidian/
  BoardConfig.mk                           <- adapted from the yunluo template (same SoC), values verified where marked
  recovery.fstab                           <- rebuilt from the real fstab.mt6789

extracted_evidence/
  device.dtb / device.dts                  <- decompiled, readable device tree, usable as-is
  fstab.obsidian                           <- full raw fstab.mt6789 (all partitions)
  vendor_default.prop                      <- all build.prop files (system/vendor/odm/product/obsidian)
```

## Why start from "yunluo" (xiaomi-mt6789-devs)

`github.com/xiaomi-mt6789-devs` already maintains a complete, working
kernel tree + LineageOS 23.0 device tree for **another Xiaomi MT6789 device**
(the Redmi Pad, codename yunluo). Same SoC, same Xiaomi/MediaTek conventions,
kernel 5.10.243 (very close to our 5.10.236). By far the best publicly
available source base — far more reliable than starting from scratch.

Repos to clone:
- `https://github.com/xiaomi-mt6789-devs/kernel_xiaomi-yunluo` (kernel branch)
- `https://github.com/xiaomi-mt6789-devs/android_device_xiaomi_yunluo` (`lineage-23.0` branch)
- `https://github.com/xiaomi-mt6789-devs/android_hardware_mediatek` (common MTK hardware tree)
- `https://github.com/xiaomi-mt6789-devs/android_vendor_xiaomi_yunluo` (adapt, do NOT copy as-is — blobs are Redmi Pad specific)

## Action plan for developers

1. **Fork `kernel_xiaomi-yunluo`** as `kernel_xiaomi_obsidian`, replace
   `arch/arm64/configs/gki_defconfig` (or the equivalent in use) with the
   `obsidian_defconfig` provided here, then `diff` against yunluo's defconfig
   to see which drivers/CONFIG_* differ (likely: modem/RIL, camera, sensors).
2. **Compare the provided `device.dts`** against
   `arch/arm64/boot/dts/mediatek/mt6789.dts` in the yunluo kernel to identify
   hardware differences (display, touch, camera, sensors) — the obsidian DTB
   is complete and usable as-is pending a real recompile.
3. **Fork `android_device_xiaomi_yunluo`** as `device_xiaomi_obsidian`,
   replace `BoardConfig.mk` with the version provided here, run
   `extract-files.py` against a phone dump (root required) to generate an
   up-to-date `proprietary-files.txt` for obsidian.
4. **`recovery.fstab`** is structurally ready; dynamic partition sizes are
   now **verified** (see `super_lp_metadata.md`), no more need to guess
   `BOARD_SUPER_PARTITION_SIZE`.
5. **Bootloader unlock required** before any flashing — see our earlier
   discussion about reported difficulties on this model.
6. Once a first `recovery.img` is built (boot header v4, so flash via
   `fastboot boot` first, never `fastboot flash recovery` — there's no
   separate recovery partition), test in priority order: decrypted `/data`
   access, zip flashing, ADB sideload.

## Limits of what can be done without the physical device

Xiaomi has **not published** GPL kernel sources for obsidian (verified on
`opensource.mi.com` and `github.com/MiCode/Xiaomi_Kernel_OpenSource` — filing
a GPLv2 issue remains a legitimate option). This kit therefore contains the
maximum extractable from the stock binary firmware: exact config, full DTB,
functional kernel binary, partition structure. Driver source code (camera,
modem, touch) remains proprietary and will need to be adapted by
trial-and-error from a similar MT6789 device, or pending an eventual Xiaomi
release.
