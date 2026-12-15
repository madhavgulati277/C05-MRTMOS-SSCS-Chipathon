v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 380 -190 540 140 {lab=Vin_D}
N 380 40 550 -300 {lab=Vin_C}
N 380 -410 550 -300 {lab=Vin_C}
N 380 250 540 140 {lab=Vin_D}
N 10 -310 80 -410 {lab=Vin_A}
N 10 -310 80 -190 {lab=Vin_A}
N 10 140 80 40 {lab=Vin_B}
N 10 140 80 250 {lab=Vin_B}
N 590 -510 620 -510 {lab=GND}
N 360 -620 380 -620 {lab=Vin}
N 150 -560 170 -560 {lab=Vdd}
C {iopin.sym} 10 -310 0 1 {name=p11 lab=Vin_A}
C {iopin.sym} 10 140 0 1 {name=p12 lab=Vin_B}
C {iopin.sym} 550 -300 0 0 {name=p13 lab=Vin_C}
C {iopin.sym} 540 140 0 0 {name=p14 lab=Vin_D}
C {ipin.sym} 150 -560 0 0 {name=p19 lab=Vdd}
C {ipin.sym} 590 -510 0 0 {name=p18 lab=GND}
C {ipin.sym} 360 -620 0 0 {name=p1 lab=Vin}
C {lab_pin.sym} 170 -260 2 1 {name=p2 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 280 -260 2 1 {name=p3 sig_type=std_logic lab=Vin}
C {lab_pin.sym} 230 -120 2 1 {name=p4 sig_type=std_logic lab=GND}
C {lab_pin.sym} 620 -510 2 0 {name=p5 sig_type=std_logic lab=GND}
C {lab_pin.sym} 380 -620 2 0 {name=p6 sig_type=std_logic lab=Vin}
C {lab_pin.sym} 170 -560 2 0 {name=p7 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 170 -30 2 1 {name=p8 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 280 -30 2 1 {name=p9 sig_type=std_logic lab=Vin}
C {lab_pin.sym} 230 110 2 1 {name=p10 sig_type=std_logic lab=GND}
C {lab_pin.sym} 180 180 2 1 {name=p15 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 290 180 2 1 {name=p16 sig_type=std_logic lab=Vin}
C {lab_pin.sym} 230 320 2 1 {name=p17 sig_type=std_logic lab=GND}
C {lab_pin.sym} 180 -480 2 1 {name=p20 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 290 -480 2 1 {name=p21 sig_type=std_logic lab=Vin}
C {lab_pin.sym} 230 -340 2 1 {name=p22 sig_type=std_logic lab=GND}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_neg_switch.sym} 230 -190 0 0 {name=x1}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_neg_switch.sym} 230 40 0 0 {name=x2}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} 230 -410 0 0 {name=x3}
C {/foss/designs/C05-MRTMOS-SSCS-Chipathon/MG_switch/cmos_switch.sym} 230 250 0 0 {name=x4}
