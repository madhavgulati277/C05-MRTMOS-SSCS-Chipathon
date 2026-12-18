RN_Gm2 layout verification
==========================

Open the hierarchical top cell from a fresh directory with the ten child files
in this ZIP. The top file is byte-for-byte identical to the input. The separate
standalone .mag file has the same name and contains the full layout flattened.
Keep the two versions in different directories.

Magic DRC
---------
Both versions returned zero errors in Magic 8.3.636 and 8.3.703 using the
supplied gf180mcuD technology and startup files. Each run checked the whole
cell and repeated the check with all instances expanded. The commands were

    drc style drc(full)
    select top cell
    drc check
    drc catchup
    drc count
    drc why
    drc find
    puts [drc listall why]

The drc logs show the count and locations for each version. No rule, exclusion
or waiver was added. The working grid is 0.005 um.

Edits
-----
The two NFET cells, the PFET cell and the NMOS capacitor in the source ZIP
were on a 0.05 um grid. Device dimensions, contacts, local Metal1 enclosures
and wells were restored on the fine grid using the device parameters, the
parent bounding boxes and the master. Truncating each corrected rectangle to
the original grid reproduces the input rectangles in those four cells.

The 100 kOhm resistor guard diffusion now clears the high-value resistor by
0.70 um on both sides. The substrate contact windows were narrowed to retain
diffusion enclosure within the original metal. The resistor body and its
terminal routing are unchanged. No routes or vias were moved or added.
The flattened file retains every top-level routing shape and original label.

LVS and extraction
------------------
Netgen 1.5.318 with the gf180mcuD setup compared both versions against
RN_Gm2_Layout.spice, top subcircuit RN_Gm2_Layout. With the master's shared
top-level port names, both circuits match uniquely. Independent comparison
before reduction found 182 devices, 102 nets and 620 terminals in both
circuits, including the four 100 kOhm devices whose terminals are all GND.
Magic can flag a missing terminal on each of these four devices during flat
extraction because their two ends share the same node. The extracted pin
assignments agree with the master.

The input has two distinct physical Vdd regions with the same port name and
index. The lower Metal2 port serves the 1.25 V divider. The two regions were
left as supplied. A match by port name does not demonstrate physical
continuity between them.

* Magic 8.3.636 default extraction preserves both Vdd names, warns about the
  separate regions and matches the master.
* Magic 8.3.703 default extraction names the lower port Vdd_uq0, adding a
  sixth terminal. This occurs on the original too. The default comparison
  fails. The only difference in the two corrected extractions is this port
  and the corresponding divider terminal.
* With "extract do unique notopports" before "extract all", Magic 8.3.703
  keeps the shared port name and gives byte-identical SPICE to 8.3.636 for
  each respective version. Both comparisons pass. This option affects SPICE
  extraction only. All DRC runs use the full style without any alteration.

The netgen logs identify the extraction version and naming mode. The
default 8.3.703 mismatch is included for comparison.

SHA-256
-------
Standalone .mag
8debec5dc1c7ddbe1e881fe64c220df22da4bfd4010ce3bd7d9f58c3c5c22369
Hierarchical top .mag and original input
889e25165f280f2ef26900b5c944d0aa12fd7ce03813a47e0a008bab1a51a3cd
Master SPICE
d51a802971cfed39b36ef0617f1cf108678682767621d3406d692125cdc6b2cc
Technology file
113d61bbffdbdf2f68b9c09b2127bc39da00ba0608611e72e5de738cf9dca582
