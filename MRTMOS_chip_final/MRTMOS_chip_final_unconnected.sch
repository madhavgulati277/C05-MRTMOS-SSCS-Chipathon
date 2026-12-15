v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
P 4 1 -1750 -10 {}
N 450 70 480 70 {lab=Vout}
N 480 70 540 70 {lab=Vout}
N 540 340 550 340 {lab=Vout}
N 550 240 550 340 {lab=Vout}
N 550 70 550 180 {lab=Vout}
N 540 70 550 70 {lab=Vout}
N -110 1430 280 1430 {lab=GND}
N -510 1430 -110 1430 {lab=GND}
N -510 1310 -110 1310 {lab=Vdd}
N -110 1310 280 1310 {lab=Vdd}
N -200 1220 -140 1220 {lab=Vdd}
N -140 1220 -140 1310 {lab=Vdd}
N -110 1430 -110 1480 {lab=GND}
N 550 180 550 240 {lab=Vout}
N -520 50 -430 50 {lab=#net1}
N 170 340 540 340 {lab=Vout}
N 40 50 150 50 {lab=#net2}
N 40 110 150 90 {lab=#net3}
N -370 50 -260 50 {lab=#net4}
N -1420 50 -1330 50 {lab=#net5}
N -1270 50 -1220 50 {lab=#net6}
N -920 50 -820 40 {lab=#net7}
N -920 110 -820 80 {lab=#net8}
N -1510 320 -1390 330 {lab=#net9}
N -1510 380 -1390 350 {lab=#net10}
N -1090 340 -830 340 {lab=#net11}
N -530 340 170 340 {lab=Vout}
C {lab_pin.sym} 300 10 0 0 {name=p1 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -1720 60 0 0 {name=p3 sig_type=std_logic lab=Vin+}
C {lab_pin.sym} -1720 40 0 0 {name=p4 sig_type=std_logic lab=Vin-}
C {capa.sym} 480 100 0 0 {name=C1
m=1
value=50p
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} 480 70 2 0 {name=p7 sig_type=std_logic lab=Vout}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/RN_Gm2/RN_gm2_ota.sym} -670 60 0 0 {name=x1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/RN_Gm3/RN_gm3_ota.sym} 300 70 0 0 {name=x2}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_6T_OTA/MG_6T_OTA.sym} -1570 50 0 0 {name=x3}
C {lab_pin.sym} -660 0 0 0 {name=p8 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -1570 -10 0 0 {name=p9 sig_type=std_logic lab=Vdd}
C {capa.sym} -400 50 1 0 {name=C2
m=1
value=750p
footprint=1206
device="ceramic capacitor"}
C {capa.sym} -1300 50 1 0 {name=C3
m=1
value=750p
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} -1310 280 0 0 {name=p14 sig_type=std_logic lab=Vdd}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/TG_gm_ff/TG_gm_ff.sym} -1240 340 0 0 {name=x5}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_power_clamp_ESD.sym} -510 1370 0 0 {name=x4}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_power_clamp_ESD.sym} -110 1370 0 0 {name=x6}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_power_clamp_ESD.sym} 280 1370 0 0 {name=x7}
C {lab_pin.sym} -200 1220 0 0 {name=p15 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1850 190 0 0 {name=p16 lab=Vdd}
C {lab_pin.sym} -1850 190 2 0 {name=p17 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1850 230 0 0 {name=p18 lab=GND}
C {lab_pin.sym} -1850 230 2 0 {name=p19 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1570 110 2 1 {name=p20 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1240 400 2 1 {name=p21 sig_type=std_logic lab=GND}
C {lab_pin.sym} -660 120 0 1 {name=p23 sig_type=std_logic lab=GND}
C {lab_pin.sym} 300 130 2 1 {name=p25 sig_type=std_logic lab=GND}
C {lab_pin.sym} 480 130 2 1 {name=p26 sig_type=std_logic lab=GND}
C {ipin.sym} -1810 320 0 0 {name=p2 lab=ffVin-}
C {ipin.sym} -1810 380 2 1 {name=p5 lab=ffVin+}
C {ipin.sym} -1180 280 0 0 {name=p6 lab=ext_bias}
C {lab_pin.sym} -110 1480 2 0 {name=p10 sig_type=std_logic lab=GND}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_cross_switch.sym} -110 80 0 0 {name=x8}
C {lab_pin.sym} -80 160 2 1 {name=p11 sig_type=std_logic lab=GND}
C {lab_pin.sym} -80 0 0 1 {name=p12 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -260 110 2 1 {name=p13 sig_type=std_logic lab=GND}
C {ipin.sym} -120 0 0 0 {name=p22 lab=Vin}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_cross_switch.sym} -1070 80 0 0 {name=x9}
C {lab_pin.sym} -1040 160 2 1 {name=p24 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1040 0 0 1 {name=p27 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -1220 110 2 1 {name=p28 sig_type=std_logic lab=GND}
C {ipin.sym} -1080 0 0 0 {name=p29 lab=Vin}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} -680 340 0 0 {name=x10}
C {lab_pin.sym} -730 270 0 0 {name=p30 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -680 410 2 1 {name=p31 sig_type=std_logic lab=GND}
C {ipin.sym} -620 270 0 1 {name=p32 lab=Vin}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} -400 890 0 0 {name=x11}
C {lab_pin.sym} -450 820 0 0 {name=p35 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -400 960 2 1 {name=p36 sig_type=std_logic lab=GND}
C {ipin.sym} -340 820 0 1 {name=p37 lab=Vin}
C {lab_pin.sym} -550 890 0 0 {name=p38 sig_type=std_logic lab=in}
C {lab_pin.sym} -250 890 0 1 {name=p39 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} -170 700 0 0 {name=x12}
C {lab_pin.sym} -220 630 0 0 {name=p40 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -170 770 2 1 {name=p41 sig_type=std_logic lab=GND}
C {ipin.sym} -110 630 0 1 {name=p42 lab=Vin}
C {lab_pin.sym} -320 700 0 0 {name=p43 sig_type=std_logic lab=in}
C {lab_pin.sym} -20 700 0 1 {name=p44 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} -1780 700 0 0 {name=x14}
C {lab_pin.sym} -1830 630 0 0 {name=p50 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -1780 770 2 1 {name=p51 sig_type=std_logic lab=GND}
C {ipin.sym} -1720 630 0 1 {name=p52 lab=Vin}
C {lab_pin.sym} -1930 700 0 0 {name=p53 sig_type=std_logic lab=in}
C {lab_pin.sym} -1630 700 0 1 {name=p54 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} -1450 890 0 0 {name=x15}
C {lab_pin.sym} -1500 820 0 0 {name=p55 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -1450 960 2 1 {name=p56 sig_type=std_logic lab=GND}
C {ipin.sym} -1390 820 0 1 {name=p57 lab=Vin}
C {lab_pin.sym} -1600 890 0 0 {name=p58 sig_type=std_logic lab=in}
C {lab_pin.sym} -1300 890 0 1 {name=p59 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} -1220 700 0 0 {name=x16}
C {lab_pin.sym} -1270 630 0 0 {name=p60 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -1220 770 2 1 {name=p61 sig_type=std_logic lab=GND}
C {ipin.sym} -1160 630 0 1 {name=p62 lab=Vin}
C {lab_pin.sym} -1370 700 0 0 {name=p63 sig_type=std_logic lab=in}
C {lab_pin.sym} -1070 700 0 1 {name=p64 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} -890 890 0 0 {name=x17}
C {lab_pin.sym} -940 820 0 0 {name=p65 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -890 960 2 1 {name=p66 sig_type=std_logic lab=GND}
C {ipin.sym} -830 820 0 1 {name=p67 lab=Vin}
C {lab_pin.sym} -1040 890 0 0 {name=p68 sig_type=std_logic lab=in}
C {lab_pin.sym} -740 890 0 1 {name=p69 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_neg_switch.sym} 480 710 0 0 {name=x13}
C {lab_pin.sym} 420 640 0 0 {name=p45 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 480 780 2 1 {name=p46 sig_type=std_logic lab=GND}
C {ipin.sym} 530 640 0 1 {name=p47 lab=Vin}
C {lab_pin.sym} 330 710 0 0 {name=p48 sig_type=std_logic lab=in}
C {lab_pin.sym} 630 710 0 1 {name=p49 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_neg_switch.sym} 230 910 0 0 {name=x18}
C {lab_pin.sym} 170 840 0 0 {name=p70 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 230 980 2 1 {name=p71 sig_type=std_logic lab=GND}
C {ipin.sym} 280 840 0 1 {name=p72 lab=Vin}
C {lab_pin.sym} 80 910 0 0 {name=p73 sig_type=std_logic lab=in}
C {lab_pin.sym} 380 910 0 1 {name=p74 sig_type=std_logic lab=out}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_neg_switch.sym} 650 910 0 0 {name=x19}
C {lab_pin.sym} 590 840 0 0 {name=p75 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 650 980 2 1 {name=p76 sig_type=std_logic lab=GND}
C {ipin.sym} 700 840 0 1 {name=p77 lab=Vin}
C {lab_pin.sym} 500 910 0 0 {name=p78 sig_type=std_logic lab=in}
C {lab_pin.sym} 800 910 0 1 {name=p79 sig_type=std_logic lab=out}
C {ipin.sym} 550 200 0 1 {name=p80 lab=Vout}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_cross_switch.sym} -1660 350 0 0 {name=x20}
C {lab_pin.sym} -1630 430 2 1 {name=p81 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1630 270 0 1 {name=p82 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1670 270 0 0 {name=p84 lab=Vin}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 70 -410 0 0 {name=x21}
C {lab_pin.sym} 70 -360 2 1 {name=p33 sig_type=std_logic lab=GND}
C {lab_pin.sym} 70 -460 0 1 {name=p34 sig_type=std_logic lab=Vdd}
C {ipin.sym} -80 -410 0 0 {name=p83 lab=P1}
C {lab_pin.sym} 220 -410 0 1 {name=p85 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 560 -410 0 0 {name=x22}
C {lab_pin.sym} 560 -360 2 1 {name=p86 sig_type=std_logic lab=GND}
C {lab_pin.sym} 560 -460 0 1 {name=p87 sig_type=std_logic lab=Vdd}
C {ipin.sym} 410 -410 0 0 {name=p88 lab=P1}
C {lab_pin.sym} 710 -410 0 1 {name=p89 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 70 -230 0 0 {name=x23}
C {lab_pin.sym} 70 -180 2 1 {name=p90 sig_type=std_logic lab=GND}
C {lab_pin.sym} 70 -280 0 1 {name=p91 sig_type=std_logic lab=Vdd}
C {ipin.sym} -80 -230 0 0 {name=p92 lab=P1}
C {lab_pin.sym} 220 -230 0 1 {name=p93 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 560 -230 0 0 {name=x24}
C {lab_pin.sym} 560 -180 2 1 {name=p94 sig_type=std_logic lab=GND}
C {lab_pin.sym} 560 -280 0 1 {name=p95 sig_type=std_logic lab=Vdd}
C {ipin.sym} 410 -230 0 0 {name=p96 lab=P1}
C {lab_pin.sym} 710 -230 0 1 {name=p97 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -910 -410 0 0 {name=x25}
C {lab_pin.sym} -910 -360 2 1 {name=p98 sig_type=std_logic lab=GND}
C {lab_pin.sym} -910 -460 0 1 {name=p99 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1060 -410 0 0 {name=p100 lab=P1}
C {lab_pin.sym} -760 -410 0 1 {name=p101 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -420 -410 0 0 {name=x26}
C {lab_pin.sym} -420 -360 2 1 {name=p102 sig_type=std_logic lab=GND}
C {lab_pin.sym} -420 -460 0 1 {name=p103 sig_type=std_logic lab=Vdd}
C {ipin.sym} -570 -410 0 0 {name=p104 lab=P1}
C {lab_pin.sym} -270 -410 0 1 {name=p105 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -910 -230 0 0 {name=x27}
C {lab_pin.sym} -910 -180 2 1 {name=p106 sig_type=std_logic lab=GND}
C {lab_pin.sym} -910 -280 0 1 {name=p107 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1060 -230 0 0 {name=p108 lab=P1}
C {lab_pin.sym} -760 -230 0 1 {name=p109 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -420 -230 0 0 {name=x28}
C {lab_pin.sym} -420 -180 2 1 {name=p110 sig_type=std_logic lab=GND}
C {lab_pin.sym} -420 -280 0 1 {name=p111 sig_type=std_logic lab=Vdd}
C {ipin.sym} -570 -230 0 0 {name=p112 lab=P1}
C {lab_pin.sym} -270 -230 0 1 {name=p113 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 70 -790 0 0 {name=x29}
C {lab_pin.sym} 70 -740 2 1 {name=p114 sig_type=std_logic lab=GND}
C {lab_pin.sym} 70 -840 0 1 {name=p115 sig_type=std_logic lab=Vdd}
C {ipin.sym} -80 -790 0 0 {name=p116 lab=P1}
C {lab_pin.sym} 220 -790 0 1 {name=p117 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 560 -790 0 0 {name=x30}
C {lab_pin.sym} 560 -740 2 1 {name=p118 sig_type=std_logic lab=GND}
C {lab_pin.sym} 560 -840 0 1 {name=p119 sig_type=std_logic lab=Vdd}
C {ipin.sym} 410 -790 0 0 {name=p120 lab=P1}
C {lab_pin.sym} 710 -790 0 1 {name=p121 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 70 -610 0 0 {name=x31}
C {lab_pin.sym} 70 -560 2 1 {name=p122 sig_type=std_logic lab=GND}
C {lab_pin.sym} 70 -660 0 1 {name=p123 sig_type=std_logic lab=Vdd}
C {ipin.sym} -80 -610 0 0 {name=p124 lab=P1}
C {lab_pin.sym} 220 -610 0 1 {name=p125 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} 560 -610 0 0 {name=x32}
C {lab_pin.sym} 560 -560 2 1 {name=p126 sig_type=std_logic lab=GND}
C {lab_pin.sym} 560 -660 0 1 {name=p127 sig_type=std_logic lab=Vdd}
C {ipin.sym} 410 -610 0 0 {name=p128 lab=P1}
C {lab_pin.sym} 710 -610 0 1 {name=p129 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -910 -790 0 0 {name=x33}
C {lab_pin.sym} -910 -740 2 1 {name=p130 sig_type=std_logic lab=GND}
C {lab_pin.sym} -910 -840 0 1 {name=p131 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1060 -790 0 0 {name=p132 lab=P1}
C {lab_pin.sym} -760 -790 0 1 {name=p133 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -420 -790 0 0 {name=x34}
C {lab_pin.sym} -420 -740 2 1 {name=p134 sig_type=std_logic lab=GND}
C {lab_pin.sym} -420 -840 0 1 {name=p135 sig_type=std_logic lab=Vdd}
C {ipin.sym} -570 -790 0 0 {name=p136 lab=P1}
C {lab_pin.sym} -270 -790 0 1 {name=p137 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -910 -610 0 0 {name=x35}
C {lab_pin.sym} -910 -560 2 1 {name=p138 sig_type=std_logic lab=GND}
C {lab_pin.sym} -910 -660 0 1 {name=p139 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1060 -610 0 0 {name=p140 lab=P1}
C {lab_pin.sym} -760 -610 0 1 {name=p141 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -420 -610 0 0 {name=x36}
C {lab_pin.sym} -420 -560 2 1 {name=p142 sig_type=std_logic lab=GND}
C {lab_pin.sym} -420 -660 0 1 {name=p143 sig_type=std_logic lab=Vdd}
C {ipin.sym} -570 -610 0 0 {name=p144 lab=P1}
C {lab_pin.sym} -270 -610 0 1 {name=p145 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -1840 -410 0 0 {name=x37}
C {lab_pin.sym} -1840 -360 2 1 {name=p146 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1840 -460 0 1 {name=p147 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1990 -410 0 0 {name=p148 lab=P1}
C {lab_pin.sym} -1690 -410 0 1 {name=p149 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -1350 -410 0 0 {name=x38}
C {lab_pin.sym} -1350 -360 2 1 {name=p150 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1350 -460 0 1 {name=p151 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1500 -410 0 0 {name=p152 lab=P1}
C {lab_pin.sym} -1200 -410 0 1 {name=p153 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -1840 -230 0 0 {name=x39}
C {lab_pin.sym} -1840 -180 2 1 {name=p154 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1840 -280 0 1 {name=p155 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1990 -230 0 0 {name=p156 lab=P1}
C {lab_pin.sym} -1690 -230 0 1 {name=p157 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -1350 -230 0 0 {name=x40}
C {lab_pin.sym} -1350 -180 2 1 {name=p158 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1350 -280 0 1 {name=p159 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1500 -230 0 0 {name=p160 lab=P1}
C {lab_pin.sym} -1200 -230 0 1 {name=p161 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -1350 -790 0 0 {name=x42}
C {lab_pin.sym} -1350 -740 2 1 {name=p166 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1350 -840 0 1 {name=p167 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1500 -790 0 0 {name=p168 lab=P1}
C {lab_pin.sym} -1200 -790 0 1 {name=p169 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_ESD_protection/MG_ESD_protection.sym} -1350 -610 0 0 {name=x44}
C {lab_pin.sym} -1350 -560 2 1 {name=p174 sig_type=std_logic lab=GND}
C {lab_pin.sym} -1350 -660 0 1 {name=p175 sig_type=std_logic lab=Vdd}
C {ipin.sym} -1500 -610 0 0 {name=p176 lab=P1}
C {lab_pin.sym} -1200 -610 0 1 {name=p177 sig_type=std_logic lab=P1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_decoder/MG_decoder.sym} 1380 -160 0 0 {name=x41}
