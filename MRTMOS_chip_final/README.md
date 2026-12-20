# C05 · MRTMOS_chip_final

Magic full DRC and KLayout main DRC both returned zero. The extracted Magic layout SPICE is identical to the uploaded file. Netgen matched both masters uniquely. Standalone KLayout schematic LVS still has its original mismatch. Calibre has not been run on this revision.

## Open the corrected design

Unzip to a fresh folder. Keep the 41 Magic files and the 858-byte `C05_ProcessMasks.gds` together. Open a new Magic session **from the folder containing the top cell**. A top-cell replacement in the old directory would load the old capacitor and other subcells.

```sh
cd MRTMOS_chip_final
export PDK_ROOT="$PWD/pdk"
magic -rcfile "$PDK_ROOT/gf180mcuD/libs.tech/magic/gf180mcuD.magicrc" MRTMOS_chip_final.mag
```

The complete checked stream is `verified/MRTMOS_chip_final.gds`. The small GDS in the main folder supplies three read-only mask cells. Preserve its name and bytes. Magic displays comment outlines for those cells and includes their actual process layers when writing GDS. Check that the three “Copying output” messages appear. Regenerating the capacitor from the unmodified PDK generator can restore its original spacing.

## Results

| Check | Uploaded layout | Revised layout |
|---|---|---|
| Magic drc(full), including recursive count | 0 | 0 |
| KLayout main DRC | 107 markers | 0 markers |
| Magic GDS export feedback | 14 | 0 |
| Magic extraction warnings | 25 | 25, identical feedback |
| Extracted SPICE vs uploaded layout | Identical | Identical |
| Netgen vs uploaded schematic | Unique match | Unique match |
| Netgen vs uploaded layout | Unique match | Unique match |
| Standalone KLayout LVS vs translated schematic | Mismatch | Same mismatch |

The Netgen comparison with the schematic matched 198 devices, 123 nets and 22 pins after reduction. Magic's 25 existing extraction warnings include five duplicate Vdd label reports and 20 missing-terminal reports. The detailed coordinates and messages are in `verified/extraction.txt`. The warnings are separate from DRC. Both input netlists are unchanged under `reference/`.

The 76,581-byte layout SPICE and master share SHA-256 `4dda5c798cad7b83057f62198ba2ef256059862b19e1d9350b60b29ecb1ceaf1`. See `verified/MRTMOS_chip_final_layout.spice`, `verified/schematic.out` and `verified/uploaded_layout.out`.

## Layout edits

| KLayout rule | Original markers | What changed |
|---|---:|---|
| NP.1 | 56 | Filled narrow N+ implant steps using Magic mask hints. Child hints keep hierarchical export consistent. |
| HRES.1 | 21 | Merged seven close HRES gaps in each of the three clamps on layer 62/0. |
| MIMTM.1 | 12 | Widened the six M4 gaps between adjacent squares from 0.60 to 1.35 µm. |
| DF.13_MV, DF.14_MV | 9, 1 | Extended existing continuous well and substrate tap diffusion in the OTA, GM3, feed-forward and buffer cells. |
| DV.2, DV.5 | 2, 2 | Filled narrow dual-gate mask steps. |
| NW.2b_MV | 2 | Adjusted the buffer N-well edges. |
| MSLOT.1 | 2 | Added three slot polygons on 36/3 inside two wide M2 regions. |

Each of the three capacitor banks still has three 100 × 100 µm squares. The pitch increased from 101.80 to 102.55 µm. The ends facing the external connections stayed fixed. The other two squares shifted by 0.75 and 1.50 µm in each bank. Their original plates, marker geometry and built-in Via4 arrays moved together. Only the existing internal M5 links span the extra space. The extracted dimensions and nominal multiplicities are unchanged. No parasitic extraction or analog performance comparison was performed.

The GDS comparison found no changes to any external drawn metal, contacts, vias, transistor gates, active device areas or any of the 333 labels. M2 slot masks affect fabrication geometry. They clear the vias and leave the same count of connected M2 components after slot subtraction. Layer 36/0 itself is unchanged. Tap extensions use existing contacts only. The longest added strip is 68.6 µm. Review the resulting tap resistance and latch-up margin before fabrication. See `verified/audit.txt`, `verified/layer_xor.csv` and `verified/cell_changes.csv`.

## Check scope and remaining issues

Magic checks the layout using the technology's Magic rules. KLayout checks masks in the GDS after export. Differences in generated implant and resistor geometry, metal slot rules, and plate-spacing tests explain why the input passed Magic while KLayout reported 107 markers. The delivered GDS was checked with the supplied GF180MCU entry deck, 5LM, 11K top metal, MiM B, flat main table, FEOL, BEOL, connectivity, off-grid and slow-via checks enabled. The reports contain 660 categories. No markers were waived or filtered. Separate density, fill, antenna, package and foundry signoff checks are outside this result.

**Independent KLayout LVS.** The standalone KLayout deck counted 62 layout pins against 22 reference pins and missed three MiM groups and three 6 V NMOS capacitors in both exports. Its MiM derivation requires layer 117/10, absent in both Magic streams. KLayout's NetlistComparer confirmed equivalence of the two layout extractions. This does not establish a schematic match in KLayout. The logs and databases under `verified/independent_lvs/` use `klayout_normalized` for the original export and `klayout_fixed` for the revised export. The diagnostic translator operates on a copy, retaining hierarchical calls and evaluating quoted diode dimensions before the PDK converter. Netgen used the uploaded masters directly.

**Calibre.** Mitch's Calibre rules were unavailable. The supplied KLayout MIMTM.10 geometry check tests Via3 against M4 inside FuseTop. All 27 original Via3 cuts on continuous M4 regions connected to the plates are outside FuseTop, nine near each bank. They remain in place. See `verified/via3_review.csv` for their current local coordinates in µm. This is a geometric review list, distinct from a Calibre error count. The archived rule also covers M4 plate extensions. Correcting that pattern would require changing connections. No I/O protection blocks were added. The earlier I/O, well, latch-up and slot reports still require a Calibre rerun on the integrated submission.

## Repeat the checks

From the project folder, run `bash verify.sh`. The script copies the entire layout into a new directory, executes the requested Magic commands, exports GDS, compares the master bytes, runs both Netgen comparisons and then runs the main KLayout DRC. Use `bash verify.sh magic` for the Magic and Netgen portion alone. The script expects Magic, Netgen, KLayout with Ruby, and Python 3 on PATH. The recorded runs used Magic 8.3.636, Netgen 1.5.318 and KLayout 0.30.0. Tool versions and traversal order can affect SPICE ordering.

The direct-load Magic command sequence is also saved in `verify/literal.tcl`, with its output in `verified/literal.log`. The full script adds a recursive count and records feedback. Compare the saved results in `verified/main.lyrdb` and `verified/before/current_main.lyrdb`. All original-export material is under `verified/before/` or labeled in the independent LVS directory.

To repeat the geometric audit with the Python klayout package (tested with 0.30.14), run

```sh
python3 verify/audit.py verified/before/original_export.gds verified/MRTMOS_chip_final.gds \
  verified/independent_lvs/klayout_normalized.lvsdb verified/independent_lvs/klayout_fixed.lvsdb
```

The optional `bash verify/independent_lvs.sh` repeats the separate KLayout schematic comparison and returns a failure for the known mismatch. The original case can be repeated by appending `verified/before/original_export.gds` as the argument.
