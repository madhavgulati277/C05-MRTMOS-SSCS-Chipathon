v {xschem version=3.4.8RC file_version=1.3
* MRTMOS. Use the accompanying ERC-corrected hierarchy. Start in MRTMOS_chip_final/. Project symbols are linked to sibling folders.
* Pins P21 and P22 are VDD and GND. A MIM block has three parallel 100 um x 100 um units.
}
G {}
K {}
V {}
S {}
F {}
E {}
L 2 3440 105 3440 2800 {}
L 2 3490 870 4490 870 {}
L 2 3440 1200 4540 1200 {}
L 4 0 105 4540 105 {}
L 4 0 1880 4540 1880 {}
L 4 0 2800 4540 2800 {}
P 2 5 0 0 4540 0 4540 2870 0 2870 0 0 {}
T {MRTMOS} 45 53 0 0 0.75 0.75 {layer=3 vcenter=true weight=bold}
T {Chip schematic} 360 53 0 0 0.55 0.55 {layer=3 vcenter=true weight=bold}
T {GF180MCU      /      20 protected signal pads      /      3 rail clamps} 3800 53 0 0 0.36 0.36 {layer=6 vcenter=true weight=bold hcenter=true}
T {01} 45 175 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Buffer and bypass} 105 175 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {02} 45 725 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Gain stages} 105 725 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {03} 45 1400 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Compensation} 105 1400 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {04} 45 1650 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Feedforward} 105 1650 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {05} 3500 175 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Switch control} 3560 175 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {06} 3500 1270 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Pad assignments} 3560 1270 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {07} 45 1950 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Signal pad protection} 105 1950 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {08} 3500 1950 0 0 0.42 0.42 {layer=6 vcenter=true weight=bold}
T {Power and ground} 3560 1950 0 0 0.46 0.46 {layer=3 vcenter=true weight=bold}
T {Signal pads connect to the core through the ESD cells below.} 45 2835 0 0 0.32 0.32 {layer=3 vcenter=true}
T {P3 and P6 share GM1_OUT on the core side of the protection cells.} 1680 2835 0 0 0.32 0.32 {layer=3 vcenter=true}
T {P14 controls S8 directly.} 3500 2835 0 0 0.32 0.32 {layer=3 vcenter=true}
T {Control} 3520 925 0 0 0.325 0.325 {layer=6 vcenter=true weight=bold}
T {Switches} 3810 925 0 0 0.325 0.325 {layer=6 vcenter=true weight=bold}
T {DEC.S4} 3520 980 0 0 0.31 0.31 {layer=3 vcenter=true}
T {S4A, S4A_N, S4B, S4B_N} 3810 980 0 0 0.31 0.31 {layer=3 vcenter=true}
T {DEC.S5} 3520 1032 0 0 0.31 0.31 {layer=3 vcenter=true}
T {S5, S5_N} 3810 1032 0 0 0.31 0.31 {layer=3 vcenter=true}
T {P14} 3520 1084 0 0 0.31 0.31 {layer=3 vcenter=true}
T {S8} 3810 1084 0 0 0.31 0.31 {layer=3 vcenter=true}
T {Other DEC outputs} 3520 1136 0 0 0.31 0.31 {layer=3 vcenter=true}
T {S1, S2, S3, S6, S7, S9} 3810 1136 0 0 0.31 0.31 {layer=3 vcenter=true}
T {P1} 3520 1340 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {GM1_P} 3640 1340 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P2} 3520 1390 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {GM1_N} 3640 1390 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P3} 3520 1440 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {GM1_OUT} 3640 1440 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P4} 3520 1490 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {COMP_P4} 3640 1490 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P5} 3520 1540 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {BUF_OUT} 3640 1540 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P6} 3520 1590 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {GM1_OUT} 3640 1590 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P7} 3520 1640 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {GM2_OUT} 3640 1640 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P8} 3520 1690 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {S7_B} 3640 1690 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P9} 3520 1740 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {S8_B} 3640 1740 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P10} 3520 1790 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {GM3_OUT} 3640 1790 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P11} 4020 1340 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {S9_A} 4140 1340 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P12} 4020 1390 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {S9_B} 4140 1390 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P13} 4020 1440 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {GMFF_AUX} 4140 1440 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P14} 4020 1490 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {CTRL_S8} 4140 1490 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P15} 4020 1540 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {DEC_15} 4140 1540 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P16} 4020 1590 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {DEC_16} 4140 1590 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P17} 4020 1640 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {DEC_17} 4140 1640 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P18} 4020 1690 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {DEC_18} 4140 1690 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P19} 4020 1740 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {DEC_19} 4140 1740 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P20} 4020 1790 0 0 0.315 0.315 {layer=5 vcenter=true weight=bold}
T {DEC_20} 4140 1790 0 0 0.315 0.315 {layer=3 vcenter=true}
T {P21} 3510 2160 0 0 0.335 0.335 {layer=5 vcenter=true weight=bold}
T {P22} 3510 2520 0 0 0.335 0.335 {layer=5 vcenter=true weight=bold}
T {Three parallel rail clamps} 3990 2090 0 0 0.405 0.405 {layer=3 vcenter=true weight=bold hcenter=true}
T {P21 and P22 connect directly to the supply rails.} 3990 2670 0 0 0.33 0.33 {layer=3 vcenter=true hcenter=true}
N 110 1060 150 1060 {lab=GM1_P}
N 110 1080 150 1080 {lab=GM1_N}
N 110 2080 190 2080 {lab=pin16}
N 110 2290 190 2290 {lab=pin21}
N 110 2500 190 2500 {lab=pin4}
N 110 2710 190 2710 {lab=pin9}
N 300 980 300 1010 {lab=pin15}
N 300 1130 300 1160 {lab=pin14}
N 340 2010 340 2030 {lab=pin14}
N 340 2130 340 2150 {lab=pin15}
N 340 2220 340 2240 {lab=pin14}
N 340 2340 340 2360 {lab=pin15}
N 340 2430 340 2450 {lab=pin14}
N 340 2550 340 2570 {lab=pin15}
N 340 2640 340 2660 {lab=pin14}
N 340 2760 340 2780 {lab=pin15}
N 450 1070 520 1070 {lab=GM1_OUT}
N 490 2080 540 2080 {lab=GM1_P}
N 490 2290 540 2290 {lab=GM1_OUT}
N 490 2500 540 2500 {lab=S9_A}
N 490 2710 540 2710 {lab=DEC_16}
N 520 690 520 830 {lab=GM1_OUT}
N 520 690 1050 690 {lab=GM1_OUT}
N 520 830 520 1070 {lab=GM1_OUT}
N 520 830 720 830 {lab=GM1_OUT}
N 520 1070 520 1450 {lab=GM1_OUT}
N 520 1070 580 1070 {lab=GM1_OUT}
N 520 1450 1050 1450 {lab=GM1_OUT}
N 640 1070 650 1070 {lab=CAP12_R}
N 650 1070 720 1070 {lab=CAP12_R}
N 750 270 750 510 {lab=BUF_OUT}
N 750 270 930 270 {lab=BUF_OUT}
N 750 510 1780 510 {lab=BUF_OUT}
N 790 2080 870 2080 {lab=pin17}
N 790 2290 870 2290 {lab=pin22}
N 790 2500 870 2500 {lab=pin5}
N 790 2710 870 2710 {lab=pin10}
N 810 730 810 760 {lab=pin14}
N 820 970 820 1000 {lab=pin14}
N 870 900 870 930 {lab=pin15}
N 870 1140 870 1170 {lab=pin15}
N 920 730 920 760 {lab=CTRL_S4}
N 930 970 930 1000 {lab=CTRL_S4}
N 1020 830 1060 830 {lab=SIG2}
N 1020 1070 1060 1070 {lab=SIG2}
N 1020 2010 1020 2030 {lab=pin14}
N 1020 2130 1020 2150 {lab=pin15}
N 1020 2220 1020 2240 {lab=pin14}
N 1020 2340 1020 2360 {lab=pin15}
N 1020 2430 1020 2450 {lab=pin14}
N 1020 2550 1020 2570 {lab=pin15}
N 1020 2640 1020 2660 {lab=pin14}
N 1020 2760 1020 2780 {lab=pin15}
N 1060 830 1060 1070 {lab=SIG2}
N 1060 1070 1130 1070 {lab=SIG2}
N 1080 200 1080 230 {lab=pin14}
N 1080 310 1080 340 {lab=pin15}
N 1080 1690 1130 1690 {lab=S9_A}
N 1080 1750 1130 1750 {lab=S9_B}
N 1090 1130 1130 1130 {lab=S7_B}
N 1150 590 1150 620 {lab=pin14}
N 1150 1350 1150 1380 {lab=pin14}
N 1170 2080 1220 2080 {lab=GM1_N}
N 1170 2290 1220 2290 {lab=GM2_OUT}
N 1170 2500 1220 2500 {lab=S9_B}
N 1170 2710 1220 2710 {lab=DEC_17}
N 1200 760 1200 790 {lab=pin15}
N 1200 1520 1200 1550 {lab=pin15}
N 1230 270 1310 270 {lab=BUF_IN}
N 1260 590 1260 620 {lab=CTRL_S3}
N 1260 1350 1260 1380 {lab=CTRL_S5}
N 1250 1010 1250 1040 {lab=CTRL_S7}
N 1250 1630 1250 1660 {lab=CTRL_S9}
N 1310 270 1460 270 {lab=BUF_IN}
N 1310 1010 1310 1040 {lab=pin14}
N 1310 1160 1310 1190 {lab=pin15}
N 1310 1630 1310 1660 {lab=pin14}
N 1310 1780 1310 1810 {lab=pin15}
N 1350 690 1950 690 {lab=GM2_OUT}
N 1350 1450 1950 1450 {lab=COMP_P4}
N 1430 1070 1440 1070 {lab=GM2_P}
N 1430 1130 1440 1130 {lab=GM2_N}
N 1430 1690 1440 1690 {lab=GMFF_P}
N 1430 1750 1440 1750 {lab=GMFF_N}
N 1440 1070 1510 1070 {lab=GM2_P}
N 1440 1130 1510 1130 {lab=GM2_N}
N 1440 1690 1510 1690 {lab=GMFF_P}
N 1440 1750 1510 1750 {lab=GMFF_N}
N 1470 2080 1550 2080 {lab=pin18}
N 1470 2290 1550 2290 {lab=pin1}
N 1470 2500 1550 2500 {lab=pin6}
N 1470 2710 1550 2710 {lab=pin11}
N 1510 1040 1510 1070 {lab=GM2_P}
N 1510 1040 1590 1040 {lab=GM2_P}
N 1510 1080 1510 1130 {lab=GM2_N}
N 1510 1080 1590 1080 {lab=GM2_N}
N 1510 1690 1510 1710 {lab=GMFF_P}
N 1510 1710 1590 1710 {lab=GMFF_P}
N 1510 1730 1510 1750 {lab=GMFF_N}
N 1510 1730 1590 1730 {lab=GMFF_N}
N 1520 270 1610 270 {lab=CBUF_R}
N 1610 270 1780 270 {lab=CBUF_R}
N 1670 1780 1670 1810 {lab=pin14}
N 1700 2010 1700 2030 {lab=pin14}
N 1700 2130 1700 2150 {lab=pin15}
N 1700 2220 1700 2240 {lab=pin14}
N 1700 2340 1700 2360 {lab=pin15}
N 1700 2430 1700 2450 {lab=pin14}
N 1700 2550 1700 2570 {lab=pin15}
N 1700 2640 1700 2660 {lab=pin14}
N 1700 2760 1700 2780 {lab=pin15}
N 1740 1630 1740 1660 {lab=pin15}
N 1750 970 1750 1000 {lab=pin15}
N 1750 1120 1750 1150 {lab=pin14}
N 1800 1780 1800 1820 {lab=GMFF_AUX}
N 1850 2080 1900 2080 {lab=GM1_OUT}
N 1850 2290 1900 2290 {lab=S7_B}
N 1850 2500 1900 2500 {lab=GMFF_AUX}
N 1850 2710 1900 2710 {lab=DEC_18}
N 1880 170 1880 200 {lab=pin14}
N 1880 410 1880 440 {lab=pin14}
N 1890 1070 1950 1070 {lab=GM2_OUT}
N 1890 1720 1920 1720 {lab=GMFF_OUT}
N 1920 1720 2050 1720 {lab=GMFF_OUT}
N 1930 340 1930 370 {lab=pin15}
N 1930 580 1930 610 {lab=pin15}
N 1950 690 1950 1070 {lab=GM2_OUT}
N 1950 1070 1990 1070 {lab=GM2_OUT}
N 1950 1310 1950 1450 {lab=COMP_P4}
N 1950 1310 2080 1310 {lab=COMP_P4}
N 1950 1450 2550 1450 {lab=COMP_P4}
N 1990 170 1990 200 {lab=CTRL_S1}
N 1990 410 1990 440 {lab=CTRL_S2}
N 2080 270 3280 270 {lab=GM3_OUT}
N 2080 510 3280 510 {lab=GM3_OUT}
N 2090 970 2090 1000 {lab=pin14}
N 2140 1140 2140 1170 {lab=pin15}
N 2150 1620 2150 1650 {lab=pin14}
N 2150 2080 2230 2080 {lab=pin19}
N 2150 2290 2230 2290 {lab=pin2}
N 2150 2500 2230 2500 {lab=pin7}
N 2150 2710 2230 2710 {lab=pin12}
N 2180 1210 2180 1240 {lab=CTRL_S4}
N 2200 970 2200 1000 {lab=CTRL_S4}
N 2200 1790 2200 1820 {lab=pin15}
N 2230 1380 2230 1410 {lab=pin15}
N 2260 1620 2260 1650 {lab=CTRL_S6}
N 2290 1070 2350 1070 {lab=CAP23_L}
N 2290 1210 2290 1240 {lab=pin14}
N 2350 1720 3280 1720 {lab=GM3_OUT}
N 2380 1310 2430 1310 {lab=SIG3}
N 2380 2010 2380 2030 {lab=pin14}
N 2380 2130 2380 2150 {lab=pin15}
N 2380 2220 2380 2240 {lab=pin14}
N 2380 2340 2380 2360 {lab=pin15}
N 2380 2430 2380 2450 {lab=pin14}
N 2380 2550 2380 2570 {lab=pin15}
N 2380 2640 2380 2660 {lab=pin14}
N 2380 2760 2380 2780 {lab=pin15}
N 2410 1070 2430 1070 {lab=SIG3}
N 2430 1070 2430 1310 {lab=SIG3}
N 2430 1070 2500 1070 {lab=SIG3}
N 2490 1130 2500 1130 {lab=S8_B}
N 2530 2080 2580 2080 {lab=COMP_P4}
N 2530 2290 2580 2290 {lab=S8_B}
N 2530 2500 2580 2500 {lab=CTRL_S8}
N 2530 2710 2580 2710 {lab=DEC_19}
N 2620 1010 2620 1040 {lab=CTRL_S8}
N 2640 1350 2640 1380 {lab=pin14}
N 2680 1010 2680 1040 {lab=pin14}
N 2680 1160 2680 1190 {lab=pin15}
N 2700 1520 2700 1550 {lab=pin15}
N 2750 1350 2750 1380 {lab=CTRL_S5}
N 2800 1070 2810 1070 {lab=GM3_P}
N 2800 1130 2810 1130 {lab=GM3_N}
N 2810 1070 2870 1070 {lab=GM3_P}
N 2810 1130 2870 1130 {lab=GM3_N}
N 2830 2080 2910 2080 {lab=pin20}
N 2830 2290 2910 2290 {lab=pin3}
N 2830 2500 2910 2500 {lab=pin8}
N 2830 2710 2910 2710 {lab=pin13}
N 2850 1450 3280 1450 {lab=GM3_OUT}
N 2870 1070 2870 1080 {lab=GM3_P}
N 2870 1080 2920 1080 {lab=GM3_P}
N 2870 1120 2870 1130 {lab=GM3_N}
N 2870 1120 2920 1120 {lab=GM3_N}
N 3060 2010 3060 2030 {lab=pin14}
N 3060 2130 3060 2150 {lab=pin15}
N 3060 2220 3060 2240 {lab=pin14}
N 3060 2340 3060 2360 {lab=pin15}
N 3060 2430 3060 2450 {lab=pin14}
N 3060 2550 3060 2570 {lab=pin15}
N 3060 2640 3060 2660 {lab=pin14}
N 3060 2760 3060 2780 {lab=pin15}
N 3070 1010 3070 1040 {lab=pin14}
N 3070 1160 3070 1190 {lab=pin15}
N 3210 2080 3260 2080 {lab=BUF_OUT}
N 3210 2290 3260 2290 {lab=GM3_OUT}
N 3210 2500 3260 2500 {lab=DEC_15}
N 3210 2710 3260 2710 {lab=DEC_20}
N 3220 1100 3280 1100 {lab=GM3_OUT}
N 3280 270 3280 510 {lab=GM3_OUT}
N 3280 510 3280 1100 {lab=GM3_OUT}
N 3280 1100 3280 1450 {lab=GM3_OUT}
N 3280 1450 3280 1720 {lab=GM3_OUT}
N 3590 2200 3650 2200 {lab=pin14}
N 3590 2560 3650 2560 {lab=pin15}
N 3650 2200 3650 2320 {lab=pin14}
N 3650 2200 3990 2200 {lab=pin14}
N 3650 2440 3650 2560 {lab=pin15}
N 3650 2560 3990 2560 {lab=pin15}
N 3760 270 3840 270 {lab=DEC_15}
N 3760 290 3840 290 {lab=pin15}
N 3760 310 3840 310 {lab=DEC_16}
N 3760 370 3780 370 {lab=pin14}
N 3760 430 3840 430 {lab=DEC_17}
N 3760 490 3780 490 {lab=pin14}
N 3760 550 3840 550 {lab=DEC_18}
N 3760 610 3780 610 {lab=pin14}
N 3760 670 3840 670 {lab=DEC_19}
N 3760 730 3780 730 {lab=pin14}
N 3760 790 3840 790 {lab=DEC_20}
N 3760 810 3780 810 {lab=pin14}
N 3780 330 3780 350 {lab=pin14}
N 3780 330 3840 330 {lab=pin14}
N 3780 350 3780 370 {lab=pin14}
N 3780 350 3840 350 {lab=pin14}
N 3780 370 3780 390 {lab=pin14}
N 3780 370 3840 370 {lab=pin14}
N 3780 390 3780 410 {lab=pin14}
N 3780 390 3840 390 {lab=pin14}
N 3780 410 3840 410 {lab=pin14}
N 3780 450 3780 470 {lab=pin14}
N 3780 450 3840 450 {lab=pin14}
N 3780 470 3780 490 {lab=pin14}
N 3780 470 3840 470 {lab=pin14}
N 3780 490 3780 510 {lab=pin14}
N 3780 490 3840 490 {lab=pin14}
N 3780 510 3780 530 {lab=pin14}
N 3780 510 3840 510 {lab=pin14}
N 3780 530 3840 530 {lab=pin14}
N 3780 570 3780 590 {lab=pin14}
N 3780 570 3840 570 {lab=pin14}
N 3780 590 3780 610 {lab=pin14}
N 3780 590 3840 590 {lab=pin14}
N 3780 610 3780 630 {lab=pin14}
N 3780 610 3840 610 {lab=pin14}
N 3780 630 3780 650 {lab=pin14}
N 3780 630 3840 630 {lab=pin14}
N 3780 650 3840 650 {lab=pin14}
N 3780 690 3780 710 {lab=pin14}
N 3780 690 3840 690 {lab=pin14}
N 3780 710 3780 730 {lab=pin14}
N 3780 710 3840 710 {lab=pin14}
N 3780 730 3780 750 {lab=pin14}
N 3780 730 3840 730 {lab=pin14}
N 3780 750 3780 770 {lab=pin14}
N 3780 750 3840 750 {lab=pin14}
N 3780 770 3840 770 {lab=pin14}
N 3780 810 3840 810 {lab=pin14}
N 3990 2200 3990 2320 {lab=pin14}
N 3990 2200 4330 2200 {lab=pin14}
N 3990 2440 3990 2560 {lab=pin15}
N 3990 2560 4330 2560 {lab=pin15}
N 4140 270 4220 270 {lab=CTRL_S5}
N 4140 290 4220 290 {lab=CTRL_S4}
N 4140 310 4220 310 {lab=CTRL_S1}
N 4140 330 4220 330 {lab=CTRL_S2}
N 4140 350 4220 350 {lab=CTRL_S3}
N 4140 370 4220 370 {lab=CTRL_S9}
N 4140 390 4220 390 {lab=CTRL_S6}
N 4140 410 4220 410 {lab=CTRL_S7}
N 4330 2200 4330 2320 {lab=pin14}
N 4330 2440 4330 2560 {lab=pin15}
C {../MG_6T_OTA/MG_6T_OTA.sym} 300 1070 2 1 {name=XGm1}
C {lab_pin.sym} 300 1160 0 1 {name=L1 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 300 980 0 1 {name=L2 sig_type=std_logic lab=pin15}
C {../RN_Gm2/RN_gm2_ota.sym} 1740 1060 2 1 {name=XGm2}
C {lab_pin.sym} 1750 1150 0 1 {name=L3 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1750 970 0 1 {name=L4 sig_type=std_logic lab=pin15}
C {../RN_Gm3/RN_gm3_ota.sym} 3070 1100 0 0 {name=XGm3}
C {lab_pin.sym} 3070 1010 0 1 {name=L5 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3070 1190 0 1 {name=L6 sig_type=std_logic lab=pin15}
C {../TG_gm_ff/TG_gm_ff.sym} 1740 1720 2 1 {name=XGmff}
C {lab_pin.sym} 1670 1810 0 1 {name=L7 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1740 1630 0 1 {name=L8 sig_type=std_logic lab=pin15}
C {../RN_buffer/RN_buffer.sym} 1080 270 0 1 {name=XBUF}
C {lab_pin.sym} 1080 200 0 1 {name=L9 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1080 340 0 1 {name=L10 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_switch.sym} 1930 270 0 0 {name=XS1}
C {lab_pin.sym} 1880 170 0 0 {name=L11 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1990 170 0 1 {name=L12 sig_type=std_logic lab=CTRL_S1}
C {lab_pin.sym} 1930 370 0 0 {name=L13 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_switch.sym} 1930 510 0 0 {name=XS2}
C {lab_pin.sym} 1880 410 0 0 {name=L14 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1990 410 0 1 {name=L15 sig_type=std_logic lab=CTRL_S2}
C {lab_pin.sym} 1930 610 0 0 {name=L16 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_switch.sym} 1200 690 0 0 {name=XS3}
C {lab_pin.sym} 1150 590 0 0 {name=L17 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1260 590 0 1 {name=L18 sig_type=std_logic lab=CTRL_S3}
C {lab_pin.sym} 1200 790 0 0 {name=L19 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_switch.sym} 870 1070 0 0 {name=XS4A}
C {lab_pin.sym} 820 970 0 0 {name=L20 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 930 970 0 1 {name=L21 sig_type=std_logic lab=CTRL_S4}
C {lab_pin.sym} 870 1170 0 0 {name=L22 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_neg_switch.sym} 870 830 0 0 {name=XS4A_N}
C {lab_pin.sym} 810 730 0 0 {name=L23 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 920 730 0 1 {name=L24 sig_type=std_logic lab=CTRL_S4}
C {lab_pin.sym} 870 930 0 0 {name=L25 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_switch.sym} 2140 1070 0 0 {name=XS4B}
C {lab_pin.sym} 2090 970 0 0 {name=L26 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2200 970 0 1 {name=L27 sig_type=std_logic lab=CTRL_S4}
C {lab_pin.sym} 2140 1170 0 0 {name=L28 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_neg_switch.sym} 2230 1310 0 1 {name=XS4B_N}
C {lab_pin.sym} 2290 1210 0 1 {name=L29 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2180 1210 0 0 {name=L30 sig_type=std_logic lab=CTRL_S4}
C {lab_pin.sym} 2230 1410 0 0 {name=L31 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_switch.sym} 1200 1450 0 0 {name=XS5}
C {lab_pin.sym} 1150 1350 0 0 {name=L32 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1260 1350 0 1 {name=L33 sig_type=std_logic lab=CTRL_S5}
C {lab_pin.sym} 1200 1550 0 0 {name=L34 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_neg_switch.sym} 2700 1450 0 0 {name=XS5_N}
C {lab_pin.sym} 2640 1350 0 0 {name=L35 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2750 1350 0 1 {name=L36 sig_type=std_logic lab=CTRL_S5}
C {lab_pin.sym} 2700 1550 0 0 {name=L37 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_switch.sym} 2200 1720 0 0 {name=XS6}
C {lab_pin.sym} 2150 1620 0 0 {name=L38 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2260 1620 0 1 {name=L39 sig_type=std_logic lab=CTRL_S6}
C {lab_pin.sym} 2200 1820 0 0 {name=L40 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_cross_switch.sym} 1280 1100 0 0 {name=XS7}
C {lab_pin.sym} 1310 1010 0 1 {name=L41 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1250 1010 0 0 {name=L42 sig_type=std_logic lab=CTRL_S7}
C {lab_pin.sym} 1310 1190 0 1 {name=L43 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_cross_switch.sym} 2650 1100 0 0 {name=XS8}
C {lab_pin.sym} 2680 1010 0 1 {name=L44 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2620 1010 0 0 {name=L45 sig_type=std_logic lab=CTRL_S8}
C {lab_pin.sym} 2680 1190 0 1 {name=L46 sig_type=std_logic lab=pin15}
C {../MG_switch/cmos_cross_switch.sym} 1280 1720 0 0 {name=XS9}
C {lab_pin.sym} 1310 1630 0 1 {name=L47 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1250 1630 0 0 {name=L48 sig_type=std_logic lab=CTRL_S9}
C {lab_pin.sym} 1310 1810 0 1 {name=L49 sig_type=std_logic lab=pin15}
C {lab_wire.sym} 1310 270 0 1 {name=L50 sig_type=std_logic lab=BUF_IN}
C {lab_wire.sym} 1610 270 0 1 {name=L51 sig_type=std_logic lab=CBUF_R}
C {lab_pin.sym} 750 270 0 0 {name=L52 sig_type=std_logic lab=BUF_OUT}
C {lab_pin.sym} 3280 1100 0 1 {name=L53 sig_type=std_logic lab=GM3_OUT}
C {lab_pin.sym} 110 1060 0 0 {name=L54 sig_type=std_logic lab=GM1_P}
C {lab_pin.sym} 110 1080 0 0 {name=L55 sig_type=std_logic lab=GM1_N}
C {lab_pin.sym} 520 690 0 0 {name=L56 sig_type=std_logic lab=GM1_OUT}
C {lab_wire.sym} 650 1070 0 1 {name=L57 sig_type=std_logic lab=CAP12_R}
C {lab_pin.sym} 1060 830 0 1 {name=L58 sig_type=std_logic lab=SIG2}
C {lab_pin.sym} 1090 1130 0 0 {name=L59 sig_type=std_logic lab=S7_B}
C {lab_wire.sym} 1440 1070 0 1 {name=L60 sig_type=std_logic lab=GM2_P}
C {lab_wire.sym} 1440 1130 0 1 {name=L61 sig_type=std_logic lab=GM2_N}
C {lab_wire.sym} 2810 1070 0 1 {name=L62 sig_type=std_logic lab=GM3_P}
C {lab_wire.sym} 2810 1130 0 1 {name=L63 sig_type=std_logic lab=GM3_N}
C {lab_wire.sym} 1440 1690 0 1 {name=L64 sig_type=std_logic lab=GMFF_P}
C {lab_wire.sym} 1440 1750 0 1 {name=L65 sig_type=std_logic lab=GMFF_N}
C {lab_pin.sym} 1950 690 0 1 {name=L66 sig_type=std_logic lab=GM2_OUT}
C {lab_wire.sym} 2290 1070 0 1 {name=L67 sig_type=std_logic lab=CAP23_L}
C {lab_pin.sym} 2430 1310 0 1 {name=L68 sig_type=std_logic lab=SIG3}
C {lab_pin.sym} 2490 1130 0 0 {name=L69 sig_type=std_logic lab=S8_B}
C {lab_pin.sym} 1950 1310 0 0 {name=L70 sig_type=std_logic lab=COMP_P4}
C {lab_pin.sym} 1080 1690 0 0 {name=L71 sig_type=std_logic lab=S9_A}
C {lab_pin.sym} 1080 1750 0 0 {name=L72 sig_type=std_logic lab=S9_B}
C {lab_pin.sym} 1800 1820 0 1 {name=L73 sig_type=std_logic lab=GMFF_AUX}
C {lab_wire.sym} 1920 1720 0 1 {name=L74 sig_type=std_logic lab=GMFF_OUT}
C {lab_pin.sym} 3760 270 0 0 {name=L75 sig_type=std_logic lab=DEC_15}
C {lab_pin.sym} 4220 270 0 1 {name=L76 sig_type=std_logic lab=CTRL_S5}
C {lab_pin.sym} 4220 290 0 1 {name=L77 sig_type=std_logic lab=CTRL_S4}
C {lab_pin.sym} 3760 290 0 0 {name=L78 sig_type=std_logic lab=pin15}
C {lab_pin.sym} 3760 310 0 0 {name=L79 sig_type=std_logic lab=DEC_16}
C {lab_pin.sym} 4220 310 0 1 {name=L80 sig_type=std_logic lab=CTRL_S1}
C {lab_pin.sym} 3760 430 0 0 {name=L81 sig_type=std_logic lab=DEC_17}
C {lab_pin.sym} 4220 330 0 1 {name=L82 sig_type=std_logic lab=CTRL_S2}
C {lab_pin.sym} 3760 550 0 0 {name=L83 sig_type=std_logic lab=DEC_18}
C {lab_pin.sym} 4220 350 0 1 {name=L84 sig_type=std_logic lab=CTRL_S3}
C {lab_pin.sym} 3760 670 0 0 {name=L85 sig_type=std_logic lab=DEC_19}
C {lab_pin.sym} 3760 790 0 0 {name=L86 sig_type=std_logic lab=DEC_20}
C {lab_pin.sym} 4220 370 0 1 {name=L87 sig_type=std_logic lab=CTRL_S9}
C {lab_pin.sym} 4220 390 0 1 {name=L88 sig_type=std_logic lab=CTRL_S6}
C {lab_pin.sym} 4220 410 0 1 {name=L89 sig_type=std_logic lab=CTRL_S7}
C {lab_pin.sym} 3760 370 0 0 {name=L90 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3760 490 0 0 {name=L91 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3760 610 0 0 {name=L92 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3760 730 0 0 {name=L93 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3760 810 0 0 {name=L94 sig_type=std_logic lab=pin14}
C {../MG_ESD_protection/MG_ESD_protection.sym} 340 2080 0 0 {name=XESD01}
C {iopin.sym} 110 2080 0 1 {name=pin16 lab=pin16 pinnumber=16 sim_pinnumber=16 pad=pin16}
C {lab_pin.sym} 540 2080 0 1 {name=L95 sig_type=std_logic lab=GM1_P}
C {lab_pin.sym} 340 2010 0 1 {name=L96 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 340 2150 0 1 {name=L97 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1020 2080 0 0 {name=XESD02}
C {iopin.sym} 790 2080 0 1 {name=pin17 lab=pin17 pinnumber=17 sim_pinnumber=17 pad=pin17}
C {lab_pin.sym} 1220 2080 0 1 {name=L98 sig_type=std_logic lab=GM1_N}
C {lab_pin.sym} 1020 2010 0 1 {name=L99 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1020 2150 0 1 {name=L100 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1700 2080 0 0 {name=XESD03}
C {iopin.sym} 1470 2080 0 1 {name=pin18 lab=pin18 pinnumber=18 sim_pinnumber=18 pad=pin18}
C {lab_pin.sym} 1900 2080 0 1 {name=L101 sig_type=std_logic lab=GM1_OUT}
C {lab_pin.sym} 1700 2010 0 1 {name=L102 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1700 2150 0 1 {name=L103 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 2380 2080 0 0 {name=XESD04}
C {iopin.sym} 2150 2080 0 1 {name=pin19 lab=pin19 pinnumber=19 sim_pinnumber=19 pad=pin19}
C {lab_pin.sym} 2580 2080 0 1 {name=L104 sig_type=std_logic lab=COMP_P4}
C {lab_pin.sym} 2380 2010 0 1 {name=L105 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2380 2150 0 1 {name=L106 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 3060 2080 0 0 {name=XESD05}
C {iopin.sym} 2830 2080 0 1 {name=pin20 lab=pin20 pinnumber=20 sim_pinnumber=20 pad=pin20}
C {lab_pin.sym} 3260 2080 0 1 {name=L107 sig_type=std_logic lab=BUF_OUT}
C {lab_pin.sym} 3060 2010 0 1 {name=L108 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3060 2150 0 1 {name=L109 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 340 2290 0 0 {name=XESD06}
C {iopin.sym} 110 2290 0 1 {name=pin21 lab=pin21 pinnumber=21 sim_pinnumber=21 pad=pin21}
C {lab_pin.sym} 540 2290 0 1 {name=L110 sig_type=std_logic lab=GM1_OUT}
C {lab_pin.sym} 340 2220 0 1 {name=L111 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 340 2360 0 1 {name=L112 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1020 2290 0 0 {name=XESD07}
C {iopin.sym} 790 2290 0 1 {name=pin22 lab=pin22 pinnumber=22 sim_pinnumber=22 pad=pin22}
C {lab_pin.sym} 1220 2290 0 1 {name=L113 sig_type=std_logic lab=GM2_OUT}
C {lab_pin.sym} 1020 2220 0 1 {name=L114 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1020 2360 0 1 {name=L115 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1700 2290 0 0 {name=XESD08}
C {iopin.sym} 1470 2290 0 1 {name=pin1 lab=pin1 pinnumber=1 sim_pinnumber=1 pad=pin1}
C {lab_pin.sym} 1900 2290 0 1 {name=L116 sig_type=std_logic lab=S7_B}
C {lab_pin.sym} 1700 2220 0 1 {name=L117 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1700 2360 0 1 {name=L118 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 2380 2290 0 0 {name=XESD09}
C {iopin.sym} 2150 2290 0 1 {name=pin2 lab=pin2 pinnumber=2 sim_pinnumber=2 pad=pin2}
C {lab_pin.sym} 2580 2290 0 1 {name=L119 sig_type=std_logic lab=S8_B}
C {lab_pin.sym} 2380 2220 0 1 {name=L120 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2380 2360 0 1 {name=L121 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 3060 2290 0 0 {name=XESD10}
C {iopin.sym} 2830 2290 0 1 {name=pin3 lab=pin3 pinnumber=3 sim_pinnumber=3 pad=pin3}
C {lab_pin.sym} 3260 2290 0 1 {name=L122 sig_type=std_logic lab=GM3_OUT}
C {lab_pin.sym} 3060 2220 0 1 {name=L123 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3060 2360 0 1 {name=L124 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 340 2500 0 0 {name=XESD11}
C {iopin.sym} 110 2500 0 1 {name=pin4 lab=pin4 pinnumber=4 sim_pinnumber=4 pad=pin4}
C {lab_pin.sym} 540 2500 0 1 {name=L125 sig_type=std_logic lab=S9_A}
C {lab_pin.sym} 340 2430 0 1 {name=L126 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 340 2570 0 1 {name=L127 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1020 2500 0 0 {name=XESD12}
C {iopin.sym} 790 2500 0 1 {name=pin5 lab=pin5 pinnumber=5 sim_pinnumber=5 pad=pin5}
C {lab_pin.sym} 1220 2500 0 1 {name=L128 sig_type=std_logic lab=S9_B}
C {lab_pin.sym} 1020 2430 0 1 {name=L129 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1020 2570 0 1 {name=L130 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1700 2500 0 0 {name=XESD13}
C {iopin.sym} 1470 2500 0 1 {name=pin6 lab=pin6 pinnumber=6 sim_pinnumber=6 pad=pin6}
C {lab_pin.sym} 1900 2500 0 1 {name=L131 sig_type=std_logic lab=GMFF_AUX}
C {lab_pin.sym} 1700 2430 0 1 {name=L132 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1700 2570 0 1 {name=L133 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 2380 2500 0 0 {name=XESD14}
C {iopin.sym} 2150 2500 0 1 {name=pin7 lab=pin7 pinnumber=7 sim_pinnumber=7 pad=pin7}
C {lab_pin.sym} 2580 2500 0 1 {name=L134 sig_type=std_logic lab=CTRL_S8}
C {lab_pin.sym} 2380 2430 0 1 {name=L135 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2380 2570 0 1 {name=L136 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 3060 2500 0 0 {name=XESD15}
C {iopin.sym} 2830 2500 0 1 {name=pin8 lab=pin8 pinnumber=8 sim_pinnumber=8 pad=pin8}
C {lab_pin.sym} 3260 2500 0 1 {name=L137 sig_type=std_logic lab=DEC_15}
C {lab_pin.sym} 3060 2430 0 1 {name=L138 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3060 2570 0 1 {name=L139 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 340 2710 0 0 {name=XESD16}
C {iopin.sym} 110 2710 0 1 {name=pin9 lab=pin9 pinnumber=9 sim_pinnumber=9 pad=pin9}
C {lab_pin.sym} 540 2710 0 1 {name=L140 sig_type=std_logic lab=DEC_16}
C {lab_pin.sym} 340 2640 0 1 {name=L141 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 340 2780 0 1 {name=L142 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1020 2710 0 0 {name=XESD17}
C {iopin.sym} 790 2710 0 1 {name=pin10 lab=pin10 pinnumber=10 sim_pinnumber=10 pad=pin10}
C {lab_pin.sym} 1220 2710 0 1 {name=L143 sig_type=std_logic lab=DEC_17}
C {lab_pin.sym} 1020 2640 0 1 {name=L144 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1020 2780 0 1 {name=L145 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 1700 2710 0 0 {name=XESD18}
C {iopin.sym} 1470 2710 0 1 {name=pin11 lab=pin11 pinnumber=11 sim_pinnumber=11 pad=pin11}
C {lab_pin.sym} 1900 2710 0 1 {name=L146 sig_type=std_logic lab=DEC_18}
C {lab_pin.sym} 1700 2640 0 1 {name=L147 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 1700 2780 0 1 {name=L148 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 2380 2710 0 0 {name=XESD19}
C {iopin.sym} 2150 2710 0 1 {name=pin12 lab=pin12 pinnumber=12 sim_pinnumber=12 pad=pin12}
C {lab_pin.sym} 2580 2710 0 1 {name=L149 sig_type=std_logic lab=DEC_19}
C {lab_pin.sym} 2380 2640 0 1 {name=L150 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 2380 2780 0 1 {name=L151 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_ESD_protection.sym} 3060 2710 0 0 {name=XESD20}
C {iopin.sym} 2830 2710 0 1 {name=pin13 lab=pin13 pinnumber=13 sim_pinnumber=13 pad=pin13}
C {lab_pin.sym} 3260 2710 0 1 {name=L152 sig_type=std_logic lab=DEC_20}
C {lab_pin.sym} 3060 2640 0 1 {name=L153 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3060 2780 0 1 {name=L154 sig_type=std_logic lab=pin15}
C {../MG_ESD_protection/MG_power_clamp_ESD.sym} 3650 2380 0 0 {name=XCLAMP1}
C {../MG_ESD_protection/MG_power_clamp_ESD.sym} 3990 2380 0 0 {name=XCLAMP2}
C {../MG_ESD_protection/MG_power_clamp_ESD.sym} 4330 2380 0 0 {name=XCLAMP3}
C {ipin.sym} 3590 2200 0 0 {name=pin14 lab=pin14 pinnumber=14 sim_pinnumber=14 pad=pin14}
C {ipin.sym} 3590 2560 0 0 {name=pin15 lab=pin15 pinnumber=15 sim_pinnumber=15 pad=pin15}
C {symbols/cap_mim_2f0fF.sym} 2380 1070 1 0 {name=C23
W=100e-6
L=100e-6
model=cap_mim_2f0fF
spiceprefix=X
m=3}
C {symbols/cap_mim_2f0fF.sym} 1490 270 1 0 {name=CBUF
W=100e-6
L=100e-6
model=cap_mim_2f0fF
spiceprefix=X
m=3}
C {symbols/cap_mim_2f0fF.sym} 610 1070 1 0 {name=C12
W=100e-6
L=100e-6
model=cap_mim_2f0fF
spiceprefix=X
m=3}
C {lab_pin.sym} 3650 2270 0 1 {name=L155 sig_type=std_logic lab=pin14}
C {lab_pin.sym} 3650 2510 0 1 {name=L156 sig_type=std_logic lab=pin15}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_decoder.sym} 3990 540 0 0 {name=x1}
