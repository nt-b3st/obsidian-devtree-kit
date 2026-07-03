# LP Metadata — super.img d'obsidian (extraite du firmware OS2.0.213.0.VOFMIXM)

Extraite manuellement (parsing du format liblp) depuis les 200 premiers Mo de
super.img (image sparse), suffisants pour couvrir geometry + metadata slots +
partition table complète (tout tient dans les ~13 Ko qui suivent le début du
fichier).

## Geometry
- magic: 0x616c4467 (LP_METADATA_GEOMETRY_MAGIC)
- metadata_max_size: 65536
- metadata_slot_count: 3
- logical_block_size: 4096

## Header
- magic: 0x414c5030 (LP_METADATA_HEADER_MAGIC)
- version: 10.2
- 14 partitions, 7 extents, 3 groupes, 1 block device

## Block device
- super: 8 053 063 680 bytes (7.50 GiB), alignment 1 048 576

## Groupes
| Groupe | max_size |
|---|---|
| default | 0 (illimité) |
| main_a | 8 042 577 920 (7.49 GiB) |
| main_b | 8 042 577 920 (7.49 GiB) |

## Partitions dynamiques (slot A actif, slot B vide/non provisionné)

| Partition | Taille (slot a) |
|---|---|
| odm_dlkm | 348 160 B (0.3 MiB) |
| product | 3 113 443 328 B (2969.2 MiB) |
| system | 828 862 464 B (790.5 MiB) |
| system_ext | 735 850 496 B (701.8 MiB) |
| vendor | 907 599 872 B (865.6 MiB) |
| vendor_dlkm | 13 033 472 B (12.4 MiB) |
| mi_ext | 877 543 424 B (836.9 MiB) |
| **Total slot A** | **6 476 681 216 B (6.03 GiB)** |

Aucune partition `odm` séparée (contrairement à certains autres devices Xiaomi) —
uniquement `odm_dlkm`. `mi_ext` confirmé (spécifique overlay Xiaomi/HyperOS).

Le slot B a `num_extents=0` pour toutes les partitions : normal, il n'est
provisionné qu'à la première mise à jour OTA A/B.
