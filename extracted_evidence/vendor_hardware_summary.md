# Matériel vérifié — vendor_a.img / vendor_dlkm_a.img (obsidian)

Extraction complète de `vendor_a.img` (907 Mo, 4086 fichiers) et
`vendor_dlkm_a.img` (13 Mo, 204 modules kernel .ko), firmware
OS2.0.213.0.VOFMIXM.

## Identité vendor
- `ro.vendor.build.fingerprint=alps/mihal/mihal:12/SP1A.210812.016/OS2.0.213.0.VOFMIXM:user/release-keys`
- Nom de board interne MediaTek/ALPS : **mihal** (référence chipset, différent
  du codename marketing "obsidian" — normal, à ne pas confondre)
- Build vendor : 24/02/2026

## Caméras (confirmé via libs `libCamera_*`)
| Rôle | Capteur |
|---|---|
| Principal | Samsung S5KHP3 (2 fournisseurs module : samsung/sunny) |
| Ultra-wide / macro | GalaxyCore GC08A8 (2 fournisseurs : aac/sunny) |
| Macro secondaire | SmartSens SC202CS (2 fournisseurs : aac/truly) |
| Frontale | OmniVision OV32D40 (2 fournisseurs : ofilm/truly) |

## Tactile — 3 familles supportées (variantes de production)
- Goodix GT9886 / GT9896S (nombreuses variantes de calibration selon panel)
- FocalTech (firmware Tianma)
- Novatek (firmware générique + variantes JDI/TM/144Hz)

## NFC — double support
- NXP SN100U (`libnfc-nxp.conf`)
- Thales/TMS (`libnfc-tms*.conf`, plusieurs variantes RF selon marché)

## Empreinte digitale
- Goodix sous écran (`goodix_sz_miui.apk`, cohérent avec la zone FOD
  447,2070 / 186×186 déjà identifiée dans le DTB)

## Vibreur / haptique
- AWINIC AW8622X / AW8624
- Foursemi FS3001
Deux familles de driver haptique supportées selon lot de production.

## Modules kernel out-of-tree (vendor_dlkm, 204 .ko)
Inclut notamment : `ged.ko` (GPU), `wmt_chrdev_wifi.ko` (WiFi MediaTek),
`ccci_dpmaif.ko` (modem data path), `camera_dip_isp6s.ko` / `camera_fdvt_isp51.ko`
(ISP caméra), `mtk-scp-audiocommon.ko` (co-processeur audio), `sec.ko`
(sécurité/TEE), modules gatekeeper/trusty (`gz_tz_system.ko`, `gz_trusty_mod.ko`).
Liste complète : `proprietary-files-vendor_dlkm.txt`.

## Ce que ça implique pour le device tree
- **Plusieurs configs caméra/tactile/haptique doivent être supportées
  simultanément** (le firmware stock détecte le matériel au runtime via un
  ID panel/capteur lu en usine) — le device tree LineageOS devra faire pareil,
  pas juste choisir une variante au hasard.
- Les modules `.ko` de `vendor_dlkm` sont déjà compilés pour le kernel
  5.10.236 exact qu'on a extrait — réutilisables tels quels tant que le
  kernel n'est pas recompilé avec une config différente (les symboles kernel
  doivent matcher).
