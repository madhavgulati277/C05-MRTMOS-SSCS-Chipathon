v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
T {xINV13   P13B = !P13} -1290 100 0 0 0.3 0.3 {}
T {xINV14   P14B = !P14} -1290 400 0 0 0.3 0.3 {}
T {xINV15   P15B = !P15} -1290 700 0 0 0.3 0.3 {}
T {xINV16   P16B = !P16} -1290 1000 0 0 0.3 0.3 {}
T {xOR_S4   S4 = P13B + P14B} -90 100 0 0 0.3 0.3 {}
T {xAND1   N1 = P15B . P16} -90 400 0 0 0.3 0.3 {}
T {xAND2   N3 = P15 . P16B} -90 700 0 0 0.3 0.3 {}
T {xAND3   N5 = P13 . P14} -90 1000 0 0 0.3 0.3 {}
T {xAND6   N8 = P14 . P13} -90 1300 0 0 0.3 0.3 {}
T {xAND_S5   S5 = P15 . S4} 1110 100 0 0 0.3 0.3 {}
T {xOR1   N2 = P14B + N1} 1110 400 0 0 0.3 0.3 {}
T {xOR2   N4 = P13B + N3} 1110 700 0 0 0.3 0.3 {}
T {xAND4   N6 = N5 . P15} 1110 1000 0 0 0.3 0.3 {}
T {xAND5   N7 = S4 . P16} 1110 1300 0 0 0.3 0.3 {}
T {xAND7   N9 = P17 . N8} 1110 1600 0 0 0.3 0.3 {}
T {xAND_S7   S7 = S4 . P17} 1110 1900 0 0 0.3 0.3 {}
T {xAND_S1   S1 = P13 . N2} 2310 400 0 0 0.3 0.3 {}
T {xAND_S2   S2 = P14 . N4} 2310 700 0 0 0.3 0.3 {}
T {xAND_S3   S3 = P16 . N6} 2310 1000 0 0 0.3 0.3 {}
T {xOR_S6   S6 = N7 + N9} 2310 1600 0 0 0.3 0.3 {}
T {xAND_S9   S9 = S6 . P19} 3510 1600 0 0 0.3 0.3 {}
N -1200 -80 -1200 -40 {lab=Vdd_INV13}
N -1200 40 -1200 80 {lab=GND}
N -1200 220 -1200 260 {lab=Vdd_INV14}
N -1200 340 -1200 380 {lab=GND}
N -1200 520 -1200 560 {lab=Vdd_INV15}
N -1200 640 -1200 680 {lab=GND}
N -1200 820 -1200 860 {lab=Vdd_INV16}
N -1200 940 -1200 980 {lab=GND}
N 0 -80 0 -40 {lab=Vdd_OR_S4}
N 0 40 0 80 {lab=GND}
N 0 220 0 260 {lab=Vdd_AND1}
N 0 340 0 380 {lab=GND}
N 0 520 0 560 {lab=Vdd_AND2}
N 0 640 0 680 {lab=GND}
N 0 820 0 860 {lab=Vdd_AND3}
N 0 940 0 980 {lab=GND}
N 0 1120 0 1160 {lab=Vdd_AND6}
N 0 1240 0 1280 {lab=GND}
N 1200 -80 1200 -40 {lab=Vdd_AND_S5}
N 1200 40 1200 80 {lab=GND}
N 1200 220 1200 260 {lab=Vdd_OR1}
N 1200 340 1200 380 {lab=GND}
N 1200 520 1200 560 {lab=Vdd_OR2}
N 1200 640 1200 680 {lab=GND}
N 1200 820 1200 860 {lab=Vdd_AND4}
N 1200 940 1200 980 {lab=GND}
N 1200 1120 1200 1160 {lab=Vdd_AND5}
N 1200 1240 1200 1280 {lab=GND}
N 1200 1420 1200 1460 {lab=Vdd_AND7}
N 1200 1540 1200 1580 {lab=GND}
N 1200 1720 1200 1760 {lab=Vdd_AND_S7}
N 1200 1840 1200 1880 {lab=GND}
N 2400 220 2400 260 {lab=Vdd_AND_S1}
N 2400 340 2400 380 {lab=GND}
N 2400 520 2400 560 {lab=Vdd_AND_S2}
N 2400 640 2400 680 {lab=GND}
N 2400 820 2400 860 {lab=Vdd_AND_S3}
N 2400 1420 2400 1460 {lab=Vdd_OR_S6}
N 2400 1540 2400 1580 {lab=GND}
N 3600 1420 3600 1460 {lab=Vdd_AND_S9}
N 3600 1540 3600 1580 {lab=GND}
N -2400 -150 1320 -150 {lab=P15}
N -2280 -150 -2280 0 {lab=P15}
N -2280 0 -1280 0 {lab=P15}
N -1080 -150 -1080 880 {lab=P15}
N -1080 880 -80 880 {lab=P15}
N -1040 -150 -1040 1220 {lab=P15}
N -1040 1220 -80 1220 {lab=P15}
N 1320 -150 1320 280 {lab=P15}
N 1320 280 2320 280 {lab=P15}
N -2400 150 1360 150 {lab=P16}
N -2240 150 -2240 300 {lab=P16}
N -2240 300 -1280 300 {lab=P16}
N -1000 150 -1000 920 {lab=P16}
N -1000 920 -80 920 {lab=P16}
N -960 150 -960 1180 {lab=P16}
N -960 1180 -80 1180 {lab=P16}
N 1360 150 1360 580 {lab=P16}
N 1360 580 2320 580 {lab=P16}
N -2400 450 160 450 {lab=P17}
N -2200 450 -2200 600 {lab=P17}
N -2200 600 -1280 600 {lab=P17}
N -920 450 -920 580 {lab=P17}
N -920 580 -80 580 {lab=P17}
N 120 -20 120 450 {lab=P17}
N 120 -20 1120 -20 {lab=P17}
N 160 450 160 920 {lab=P17}
N 160 920 1120 920 {lab=P17}
N -2400 750 1400 750 {lab=P18}
N -2160 750 -2160 900 {lab=P18}
N -2160 900 -1280 900 {lab=P18}
N -880 320 -880 750 {lab=P18}
N -880 320 -80 320 {lab=P18}
N 200 750 200 1220 {lab=P18}
N 200 1220 1120 1220 {lab=P18}
N 1400 750 1400 880 {lab=P18}
N 1400 880 2320 880 {lab=P18}
N -2400 1050 280 1050 {lab=P19}
N 240 1050 240 1480 {lab=P19}
N 240 1480 1120 1480 {lab=P19}
N 280 1050 280 1820 {lab=P19}
N 280 1820 1120 1820 {lab=P19}
N -2400 1350 2520 1350 {lab=P20}
N 2780 1350 2780 1520 {lab=P20}
N -1120 0 -840 0 {lab=#net1}
N -840 0 -840 1650 {lab=#net1}
N -840 1650 320 1650 {lab=#net1}
N -800 -20 -800 1650 {lab=#net1}
N -800 -20 -80 -20 {lab=#net1}
N 320 580 320 1650 {lab=#net1}
N 320 580 1120 580 {lab=#net1}
N -1120 300 -760 300 {lab=#net2}
N -760 300 -760 1950 {lab=#net2}
N -760 1950 360 1950 {lab=#net2}
N -720 20 -720 1950 {lab=#net2}
N -720 20 -80 20 {lab=#net2}
N 360 280 360 1950 {lab=#net2}
N 360 280 1120 280 {lab=#net2}
N -1120 600 -680 600 {lab=#net3}
N -680 280 -680 600 {lab=#net3}
N -680 280 -80 280 {lab=#net3}
N -1120 900 -640 900 {lab=#net4}
N -640 620 -640 900 {lab=#net4}
N -640 620 -80 620 {lab=#net4}
N 80 0 440 0 {lab=S4}
N 400 0 400 1780 {lab=S4}
N 400 20 1120 20 {lab=S4}
N 400 1180 1120 1180 {lab=S4}
N 400 1780 1120 1780 {lab=S4}
N 80 300 480 300 {lab=#net5}
N 480 300 480 320 {lab=#net5}
N 480 320 1120 320 {lab=#net5}
N 80 600 520 600 {lab=#net6}
N 520 600 520 620 {lab=#net6}
N 520 620 1120 620 {lab=#net6}
N 80 900 560 900 {lab=#net7}
N 560 880 560 900 {lab=#net7}
N 560 880 1120 880 {lab=#net7}
N 80 1200 600 1200 {lab=#net8}
N 600 1200 600 1520 {lab=#net8}
N 600 1520 1120 1520 {lab=#net8}
N 1280 0 1440 0 {lab=S5}
N 1280 300 1480 300 {lab=#net9}
N 1480 300 1480 320 {lab=#net9}
N 1480 320 2320 320 {lab=#net9}
N 1280 600 1520 600 {lab=#net10}
N 1520 600 1520 620 {lab=#net10}
N 1520 620 2320 620 {lab=#net10}
N 1280 900 1560 900 {lab=#net11}
N 1560 900 1560 920 {lab=#net11}
N 1560 920 2320 920 {lab=#net11}
N 1280 1200 1600 1200 {lab=#net12}
N 1600 1200 1600 1480 {lab=#net12}
N 1600 1480 2320 1480 {lab=#net12}
N 1280 1500 1640 1500 {lab=#net13}
N 1640 1500 1640 1520 {lab=#net13}
N 1640 1520 2320 1520 {lab=#net13}
N 1280 1800 1680 1800 {lab=S7}
N 2480 300 2560 300 {lab=S1}
N 2480 600 2600 600 {lab=S2}
N 2480 900 2640 900 {lab=S3}
N 2480 1500 2720 1500 {lab=S6}
N 2680 1480 2680 1500 {lab=S6}
N 2680 1480 3520 1480 {lab=S6}
N 2720 1500 2720 1690 {lab=S6}
N 2780 1520 3450 1520 {lab=P20}
N 2520 1350 2780 1350 {lab=P20}
N -2810 40 -2770 40 {lab=GND}
N 3450 1520 3520 1520 {lab=P20}
N 3680 1500 3750 1500 {lab=S9}
N 2400 940 2400 980 {lab=GND}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_not_gate.sym} -1200 0 0 0 {name=xINV13}
C {lab_pin.sym} -1200 -80 1 0 {name=l1 sig_type=std_logic lab=Vdd_INV13}
C {lab_pin.sym} -1200 80 3 0 {name=l2 sig_type=std_logic lab=GND}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_not_gate.sym} -1200 300 0 0 {name=xINV14}
C {lab_pin.sym} -1200 220 1 0 {name=l3 sig_type=std_logic lab=Vdd_INV14}
C {lab_pin.sym} -1200 380 3 0 {name=l4 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1200 520 1 0 {name=l5 sig_type=std_logic lab=Vdd_INV15}
C {lab_pin.sym} -1200 680 3 0 {name=l6 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1200 820 1 0 {name=l7 sig_type=std_logic lab=Vdd_INV16}
C {lab_pin.sym} -1200 980 3 0 {name=l8 sig_type=std_logic lab=GND}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_or_gate.sym} 0 0 0 0 {name=xOR_S4}
C {lab_pin.sym} 0 -80 1 0 {name=l9 sig_type=std_logic lab=Vdd_OR_S4}
C {lab_pin.sym} 0 80 3 0 {name=l10 sig_type=std_logic lab=GND}
C {lab_pin.sym} 0 220 1 0 {name=l11 sig_type=std_logic lab=Vdd_AND1}
C {lab_pin.sym} 0 380 3 0 {name=l12 sig_type=std_logic lab=GND}
C {lab_pin.sym} 0 520 1 0 {name=l13 sig_type=std_logic lab=Vdd_AND2}
C {lab_pin.sym} 0 680 3 0 {name=l14 sig_type=std_logic lab=GND}
C {lab_pin.sym} 0 820 1 0 {name=l15 sig_type=std_logic lab=Vdd_AND3}
C {lab_pin.sym} 0 980 3 0 {name=l16 sig_type=std_logic lab=GND}
C {lab_pin.sym} 0 1120 1 0 {name=l17 sig_type=std_logic lab=Vdd_AND6}
C {lab_pin.sym} 0 1280 3 0 {name=l18 sig_type=std_logic lab=GND}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 1200 0 0 0 {name=xAND_S5}
C {lab_pin.sym} 1200 -80 1 0 {name=l19 sig_type=std_logic lab=Vdd_AND_S5}
C {lab_pin.sym} 1200 80 3 0 {name=l20 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1200 220 1 0 {name=l21 sig_type=std_logic lab=Vdd_OR1}
C {lab_pin.sym} 1200 380 3 0 {name=l22 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1200 520 1 0 {name=l23 sig_type=std_logic lab=Vdd_OR2}
C {lab_pin.sym} 1200 680 3 0 {name=l24 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1200 820 1 0 {name=l25 sig_type=std_logic lab=Vdd_AND4}
C {lab_pin.sym} 1200 980 3 0 {name=l26 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1200 1120 1 0 {name=l27 sig_type=std_logic lab=Vdd_AND5}
C {lab_pin.sym} 1200 1280 3 0 {name=l28 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1200 1420 1 0 {name=l29 sig_type=std_logic lab=Vdd_AND7}
C {lab_pin.sym} 1200 1580 3 0 {name=l30 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1200 1720 1 0 {name=l31 sig_type=std_logic lab=Vdd_AND_S7}
C {lab_pin.sym} 1200 1880 3 0 {name=l32 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2400 220 1 0 {name=l33 sig_type=std_logic lab=Vdd_AND_S1}
C {lab_pin.sym} 2400 380 3 0 {name=l34 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2400 520 1 0 {name=l35 sig_type=std_logic lab=Vdd_AND_S2}
C {lab_pin.sym} 2400 680 3 0 {name=l36 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2400 820 1 0 {name=l37 sig_type=std_logic lab=Vdd_AND_S3}
C {lab_pin.sym} 2400 980 3 0 {name=l38 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2400 1420 1 0 {name=l39 sig_type=std_logic lab=Vdd_OR_S6}
C {lab_pin.sym} 2400 1580 3 0 {name=l40 sig_type=std_logic lab=GND}
C {lab_pin.sym} 3600 1420 1 0 {name=l41 sig_type=std_logic lab=Vdd_AND_S9}
C {lab_pin.sym} 3600 1580 3 0 {name=l42 sig_type=std_logic lab=GND}
C {ipin.sym} -2400 -150 0 0 {name=p_P13 lab=P15}
C {ipin.sym} -2400 150 0 0 {name=p_P14 lab=P16}
C {ipin.sym} -2400 450 0 0 {name=p_P15 lab=P17}
C {ipin.sym} -2400 750 0 0 {name=p_P16 lab=P18}
C {ipin.sym} -2390 1050 0 0 {name=p_P17 lab=P19}
C {ipin.sym} -2380 1350 0 0 {name=p_P19 lab=P20}
C {opin.sym} 440 0 0 0 {name=p_S4 lab=S4}
C {opin.sym} 1440 0 0 0 {name=p_S5 lab=S5}
C {opin.sym} 1680 1800 0 0 {name=p_S7 lab=S7}
C {opin.sym} 2560 300 0 0 {name=p_S1 lab=S1}
C {opin.sym} 2600 600 0 0 {name=p_S2 lab=S2}
C {opin.sym} 2640 900 0 0 {name=p_S3 lab=S3}
C {opin.sym} 2720 1690 0 0 {name=p_S6 lab=S6}
C {opin.sym} 3750 1500 0 0 {name=p_S9 lab=S9}
C {ipin.sym} -2810 40 0 0 {name=p_P2 lab=GND}
C {lab_pin.sym} -2770 40 2 0 {name=l44 sig_type=std_logic lab=GND}
C {ipin.sym} -2830 200 0 0 {name=p_Vdd_INV13 lab=Vdd_INV13}
C {ipin.sym} -2830 260 0 0 {name=p_Vdd_INV14 lab=Vdd_INV14}
C {ipin.sym} -2830 320 0 0 {name=p_Vdd_INV15 lab=Vdd_INV15}
C {ipin.sym} -2830 380 0 0 {name=p_Vdd_INV16 lab=Vdd_INV16}
C {ipin.sym} -2830 440 0 0 {name=p_Vdd_OR_S4 lab=Vdd_OR_S4}
C {ipin.sym} -2830 500 0 0 {name=p_Vdd_AND1 lab=Vdd_AND1}
C {ipin.sym} -2830 560 0 0 {name=p_Vdd_AND2 lab=Vdd_AND2}
C {ipin.sym} -2830 620 0 0 {name=p_Vdd_AND3 lab=Vdd_AND3}
C {ipin.sym} -2830 680 0 0 {name=p_Vdd_AND6 lab=Vdd_AND6}
C {ipin.sym} -2830 740 0 0 {name=p_Vdd_AND_S5 lab=Vdd_AND_S5}
C {ipin.sym} -2830 800 0 0 {name=p_Vdd_OR1 lab=Vdd_OR1}
C {ipin.sym} -2830 860 0 0 {name=p_Vdd_OR2 lab=Vdd_OR2}
C {ipin.sym} -2830 920 0 0 {name=p_Vdd_AND4 lab=Vdd_AND4}
C {ipin.sym} -2830 980 0 0 {name=p_Vdd_AND5 lab=Vdd_AND5}
C {ipin.sym} -2830 1040 0 0 {name=p_Vdd_AND7 lab=Vdd_AND7}
C {ipin.sym} -2830 1100 0 0 {name=p_Vdd_AND_S7 lab=Vdd_AND_S7}
C {ipin.sym} -2830 1160 0 0 {name=p_Vdd_AND_S1 lab=Vdd_AND_S1}
C {ipin.sym} -2830 1220 0 0 {name=p_Vdd_AND_S2 lab=Vdd_AND_S2}
C {ipin.sym} -2830 1280 0 0 {name=p_Vdd_AND_S3 lab=Vdd_AND_S3}
C {ipin.sym} -2830 1340 0 0 {name=p_Vdd_OR_S6 lab=Vdd_OR_S6}
C {ipin.sym} -2830 1400 0 0 {name=p_Vdd_AND_S9 lab=Vdd_AND_S9}
C {lab_pin.sym} -2830 200 2 0 {name=l43 sig_type=std_logic lab=Vdd_INV13}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_not_gate.sym} -1200 600 0 0 {name=xINV1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_not_gate.sym} -1200 900 0 0 {name=xINV2}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_or_gate.sym} 1200 300 0 0 {name=xOR_S1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_or_gate.sym} 1200 600 0 0 {name=xOR_S2}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_or_gate.sym} 2400 1500 0 0 {name=xOR_S3}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 2400 300 0 0 {name=xAND_S1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 2400 600 0 0 {name=xAND_S2}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 2400 900 0 0 {name=xAND_S3}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 3600 1500 0 0 {name=xAND_S4}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 1200 1500 0 0 {name=xAND_S6}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 1200 1200 0 0 {name=xAND_S7}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 1200 900 0 0 {name=xAND_S8}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 0 300 0 0 {name=xOR_S5}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 0 600 0 0 {name=xOR_S6}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 0 900 0 0 {name=xOR_S7}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 0 1200 0 0 {name=xOR_S8}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_and_gate.sym} 1200 1800 0 0 {name=xOR_S9}
