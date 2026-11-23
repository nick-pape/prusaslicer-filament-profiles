# PrusaSlicer filament profiles

Researched PrusaSlicer filament profiles for an **Original Prusa MK4 (Input Shaper) with and without MMU3**, covering the spools I actually own. Each material comes in three nozzle variants:

| Suffix | Nozzle |
|---|---|
| `@HF0.4` | 0.4 high-flow |
| `@MK4` | 0.4 standard |
| `@MK4 0.6` | 0.6 standard |
| `@HF0.6` | 0.6 high-flow (single extruder, or MMU3 via the `MK4 MMU3 HF0.6` printer preset below) |

Every profile builds on the closest official Prusa preset and only overrides what the manufacturer's data (or a documented judgment call) says should differ. All 144 profiles were slice-tested with the PrusaSlicer CLI.

## Install

Clone the repo, then run the sync script and restart PrusaSlicer:

```powershell
# Windows
git clone https://github.com/nick-pape/prusaslicer-filament-profiles
cd prusaslicer-filament-profiles
.\sync.ps1
```

```bash
# macOS / Linux
./sync.sh
```

The sync copies `filament/` and `hand-built/` into PrusaSlicer's user filament folder, and `printer/` into its user printer folder (`%APPDATA%\PrusaSlicer\filament`, `~/Library/Application Support/PrusaSlicer/filament`, or `~/.config/PrusaSlicer/filament`). On later runs it updates changed files and removes profiles it installed that have since been deleted from the repo. It never touches profiles you made yourself. Use `-WhatIf` / `DRY_RUN=1` to preview.

The profiles target the `MK4`, `MK4IS` and `MK4ISMMU3` printer models (plus MK3.9). The matching Prusa printer profiles must be installed via the Configuration Wizard.

## Materials

| Profile | MMU3 | Abrasive | Notes |
|---|:-:|:-:|---|
| Elegoo PLA Galaxy | ✓ | ✓ | Glitter; Elegoo says hardened nozzle. Flow capped per Elegoo's own slicer profile. |
| Elegoo PLA Matte | ✓ | | Based on Prusa's Elegoo PLA; lower flow cap. |
| Elegoo PLA+ | ✓ | | Elegoo's PLA+ doesn't need hotter temps (215 °C recommended). |
| Elegoo PETG | ✓ | | Generic PETG base; vendor, cost and spool weight filled in. |
| Elegoo Rapid PETG Gray | ✓ | | Prusa's tuned preset; cost, color and density only. (Name avoids clashing with the system preset.) |
| FilaCube PLA 2 | ✓ | | 215 °C, bed 60 °C first layer then 50 °C, per FilaCube's guide. Pantone 159 C. |
| 3DHoJor PLA | ✓ | | Generic PLA values are within spec. |
| SUNLU PLA Glow | ✓ | ✓ | Phosphor filler; flow capped. |
| Overture Rock PLA | ✓ | ✓ | Marble-powder stone finish (Sedimentary Rock, Desert Bluff gradient). Mildly abrasive per Overture; density 1.37; flow caps are judgment. |
| RAMBERY Silk Rainbow PLA | ✓ | | Prusa silk preset; HF capped at 7 mm³/s. |
| RAMBERY Matte Rainbow PLA | ✓ | | Behaves like standard PLA. |
| CC3D Silk PLA | ✓ | | 215 °C max; flow 6/8 mm³/s. |
| LANDU Silk Tri-Color PLA | ✓ | | Coextruded tri-color; 215 °C. |
| kexcelled Silk PLA | ✓ | | Toughened silk. |
| HZST3D Marble PETG | ✓ | | 255 °C, low flow (clog reports); 0.6 nozzle preferred. |
| JAREES Metallic PETG | ✓ | | Pigment only, no metal filler. |
| Stronghero3D PETG Rainbow | ✓ | | Translucent gradient. |
| iSANGHU PETG Translucent | ✓ | | High-flow grade; flow raised (validate with a flow test). |
| Overture TPU 95A | | | Generic FLEX base. |
| ZIRO TPU 95A Gradient | | | "Fast color change" means a short-pitch gradient, not high-speed. |
| AMOLEN TPU 95A Glow | | ✓ | Shorter, slower retraction per AMOLEN. |
| ColorFabb VarioShore TPU 92A / 80A / 65A / 55A | | | Foaming TPU: hardness is set by temperature (195 / 205 / 220 / 240 °C) with matching flow (0.95 / 0.75 / 0.68 / 0.60). |
| Siraya Tech PEBA Air | | | Foaming PEBA. 250 °C, extrusion multiplier 0.75 ("medium foam"); notes include Siraya's temp → hardness → flow table. |
| YXPOLYER PC-CF | | ✓ | 270–275 °C, bed 105 °C. Glue stick on satin/textured PEI. |
| Fused Materials PVA | ✓ | | Water-soluble support. **Pair with PLA only** on a single-nozzle MMU3. |
| Siraya Tech Support PET Ivory | ✓ | | Breakaway (not soluble) zero-Z-gap support for PET/PET-CF. 280 °C and bed 100 °C to match Elegoo PET-CF, fan off. Notes carry Siraya's support settings (Z gap 0, XY 0.3–0.6 mm, 3–5 interface layers). Also `@HF0.6`. |
| Elegoo PET-CF *(hand-built)* | ✓ | ✓ | Tuned for strength (280 °C, extrusion multiplier 1.03, low fan). Also MK4S variants. The 0.6 variants are tuned for MMU3 + HIPS soluble interface: 270 °C, 8 mm³/s, extrusion multiplier 1.03, retract 1.0 mm, z-hop 0.4 mm. `@HF0.6` (ObXidian HF 0.6) is the single-filament baseline: 280 °C (temp tower), Elegoo's flow 0.98, 8 mm³/s and fans, pressure advance 0.05; needs the MK4IS HF0.6 nozzle enabled in the Configuration Wizard. |
| Gizmo Dorks HIPS *(hand-built)* | ✓ | | Limonene-soluble support for PET-CF (load in MMU slot 5 for Prusa's SOLUBLE print profiles). 0.6 variants run at 235 °C (35 °C below PET-CF) for cleaner MMU tips and less stringing, with 4 cooling moves, z-hop 0.4 mm, 0.1 mm restart extra and a 2 s toolchange delay. |
| Prusament PLA / PLA Blend / PETG / PC Blend | ✓ | | One profile per color: thin children of the official presets with only color and price changed. |

**MMU3:** flexible filaments and CF polycarbonate are excluded (`! single_extruder_multi_material`), following Prusa. Everything else, including CF PET and PVA, is allowed on the MMU3, which Prusa's generic presets for those materials don't do.

**Abrasive** profiles set `filament_abrasive = 1`, so use a hardened, ruby or ObXidian nozzle with them.

**Caveats**
- Color hex values are mostly estimates from product photos. Prusament colors come from SpoolmanDB / filamentcolors.xyz.
- Prices are October 2026 snapshots.
- Volumetric speed limits marked as judgment in `specs.py` have not been flow-tested.

## How it works

- **`specs.py`**: the source of truth. For each material it lists the Prusa parent preset per nozzle, the overrides, MMU3 compatibility and notes.
- **`gen.py`**: resolves each parent through the `inherits` chain in your installed `PrusaResearch.ini` and writes a complete `.ini` to `filament/`:
  - Every key is written explicitly, in PrusaSlicer's own key order (`data/template_keys.ini`).
  - Keys the chain doesn't set fall back to PrusaSlicer's defaults (`data/defaults.ini`).
  - `compatible_printers_condition` is written explicitly, so each variant only appears for its own nozzle.
  - Run `python gen.py` for a dry-run summary, or `python gen.py --write` to regenerate.
- **`hand-built/`**: profiles made by hand before the generator existed.
- **`printer/`**: user printer presets. `MK4 MMU3 0.6 - toolchange temp wait` is the stock `Original Prusa MK4 MMU3 0.6 nozzle` plus a `toolchange_gcode` that waits (`M109 R`) for the incoming filament's temperature: before `T` when it is cooler (so HIPS isn't loaded into a 270 °C nozzle), after `T` otherwise (so PET-CF doesn't prime cold). On the first layer (`layer_num <= 0`) it uses `first_layer_temperature`. PrusaSlicer's own wipe tower only sets temperatures with `M104` and never waits. Note that PrusaSlicer macros don't short-circuit `and`, so the `previous_extruder >= 0` guard has to be a nested `if`.
  `MK4 MMU3 HF0.6` is the stock `Original Prusa MK4 MMU3 0.6 nozzle` with Prusa's high-flow deltas (`nozzle_high_flow`, `multimaterial_purging = 240`, as in their MMU3 HF0.4 printer), since Prusa ships no MMU3 HF0.6 printer. It keeps the stock tool-change G-code: with Elegoo PET-CF and Siraya Support PET both at 280 °C there's no temperature swing to wait for.
- **`tools/slicetest.sh`**: run after syncing. It slices a test part with every profile on the single-extruder and MMU3 printers, and checks that PrusaSlicer actually used the requested presets. The CLI silently falls back to another preset when one fails to load, so this check matters.

### Lessons learned

- **Notes must stay on one line.** `filament_notes` must use literal `\n`; a real newline makes PrusaSlicer reject the whole file.
- **Name clashes are silent.** A user preset named exactly like a system preset is shadowed without any error.
- **Pick the right parent for MK4IS.** On standard nozzles, `Generic PLA/PETG @PG` excludes the MK4IS; use `@PGIS` instead.
- **Prusa's own exclusions.** Prusa's CF, ABS/HIPS and flex presets exclude MMU setups, and some exclude HF nozzles.

Generated against PrusaSlicer 2.9.4, vendor bundle PrusaResearch 2.4.16.

## Sources

| Material | Sources |
|---|---|
| Elegoo PLA / Matte / PLA+ / Galaxy | [us.elegoo.com compare page](https://us.elegoo.com/pages/compare-products), [Elegoo OrcaSlicer profiles](https://github.com/SoftFever/OrcaSlicer/tree/main/resources/profiles/Elegoo/filament) |
| Elegoo PETG / Rapid PETG | Elegoo Amazon spec blocks; [Prusa forum: Elegoo Rapid PETG](https://forum.prusa3d.com/forum/filament-materials-and-techniques/print-settings-for-elegoo-rapid-petg/); [Hackaday comparison](https://hackaday.com/2025/07/19/elegoo-rapid-petg-vs-petg-pro-same-price-similar-specs-which-to-buy/) |
| Elegoo PET-CF | [Elegoo PET-CF](https://us.elegoo.com/products/pet-cf), [SpoolScout datasheet](https://www.spoolscout.com/data-sheets/elegoo/pet-pet-cf) |
| FilaCube PLA 2 | [FilaCube PLA 2 tips](https://www.filacube.com/pages/3d-printing-tips-for-printing-filacube-pla-2-filaments) |
| SUNLU Glow | [SUNLU store](https://store.sunlu.com/products/1-75mm-sunlu-glow-in-the-darkluminous-3d-printer-filament-1kg-roll) |
| kexcelled | [kexcelled K5 Silk](https://kexcelled3d.com/products/the-k5-pla-silk) |
| Overture TPU | [Overture TPU](https://overture3d.com/products/overture-tpu-filament-1-75mm), [Overture TPU TDS](https://overture3d.com/cdn/shop/files/OVERTURE_TPU_95A_2.0_TDS_EN.pdf) |
| ZIRO TPU | [ziro3d.com](https://ziro3d.com/products/ziro-shore-95a-hardness-tpu-filament-1-75mm-flex-lime) |
| AMOLEN TPU Glow | [amolen.com](https://amolen.com/products/tpu-glow) |
| Siraya PEBA Air | [user manual](https://siraya.tech/pages/siraya-tech-peba-air-70a-95a-user-manual), [TDS](https://siraya.tech/pages/siraya-tech-rebound-peba-air-70a-95a-tds) |
| colorFabb varioShore | [colorFabb](https://colorfabb.com/varioshore-tpu-black), [Prusa forum hardness tests](https://forum.prusa3d.com/forum/prusaslicer/which-settings-to-change-to-print-colorfabb-varioshore-tpu-at-different-temperatures) |
| YXPOLYER PC-CF | [yxpolyer.com](https://yxpolyer.com/products/pc-cf), [Prusa KB: PC](https://help.prusa3d.com/article/polycarbonate-pc_165812) |
| PVA | [Fused Materials](https://fusedmaterials.com/product/fused-materials-pva-3d-filament/), [Prusa KB: PVA/BVOH](https://help.prusa3d.com/article/water-soluble-materials-pva-bvoh_162860) |
| HIPS | [Gizmo Dorks](https://gizmodorks.com/hips-3d-printer-filament/), [Prusa KB: HIPS](https://help.prusa3d.com/article/hips_167118) |
| Prusament colors | [SpoolmanDB](https://github.com/Donkie/SpoolmanDB), [filamentcolors.xyz](https://filamentcolors.xyz) |
| Other brands | Product listings: HZST3D, JAREES, Stronghero3D, iSANGHU, RAMBERY, CC3D, LANDU, 3DHoJor |
