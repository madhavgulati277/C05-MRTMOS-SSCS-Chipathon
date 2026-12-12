v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
P 4 1 900 -30 {}
P 4 1 320 -100 {}
N 50 -40 120 -40 {lab=GND}
N 220 -40 290 -40 {lab=GND}
N 330 -40 360 -40 {lab=Vin-}
N 60 -250 60 -190 {lab=Vdd}
N 60 -250 280 -250 {lab=Vdd}
N 280 -250 280 -190 {lab=Vdd}
N 50 -190 60 -190 {lab=Vdd}
N 280 -190 290 -190 {lab=Vdd}
N 90 -160 250 -160 {lab=#net1}
N 50 -130 50 -70 {lab=#net1}
N 50 -130 60 -130 {lab=#net1}
N 280 -130 290 -130 {lab=Vout}
N 290 -130 290 -70 {lab=Vout}
N 50 -100 140 -100 {lab=#net1}
N 140 -160 140 -100 {lab=#net1}
N 50 -10 50 40 {lab=#net2}
N 50 40 290 40 {lab=#net2}
N 290 -10 290 40 {lab=#net2}
N 170 100 240 100 {lab=GND}
N 170 190 240 190 {lab=GND}
N 170 40 170 70 {lab=#net2}
N 170 130 170 160 {lab=#net3}
N 170 220 170 270 {lab=GND}
N 170 -330 170 -250 {lab=Vdd}
N 130 -330 170 -330 {lab=Vdd}
N -50 100 130 100 {lab=#net4}
N -50 190 130 190 {lab=#net5}
N -120 -60 -120 20 {lab=Vdd}
N -120 80 -120 110 {lab=#net4}
N -120 100 -50 100 {lab=#net4}
N -120 170 -120 210 {lab=#net5}
N -120 190 -50 190 {lab=#net5}
N -120 270 -120 290 {lab=GND}
N -20 -160 60 -160 {lab=Vdd}
N 280 -160 360 -160 {lab=Vdd}
N 290 -90 440 -90 {lab=Vout}
N -120 -120 -0 -120 {lab=Vin+}
N -0 -120 -0 -40 {lab=Vin+}
N -0 -40 10 -40 {lab=Vin+}
N 360 -60 530 -60 {lab=Vin-}
N 360 -60 360 -40 {lab=Vin-}
N -190 -30 -120 -30 {lab=Vdd}
N -190 100 -120 100 {lab=#net4}
N -190 190 -120 190 {lab=#net5}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 265 -160 2 1 {name=M4
L=2u
W=28u
nf=14
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_05v0
spiceprefix=X
}
C {ipin.sym} 130 -330 0 0 {name=p2 lab=Vdd}
C {ipin.sym} -120 -120 0 0 {name=p5 lab=Vin+
}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 310 -40 0 1 {name=M2
L=1u
W=16u
nf=8
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {ipin.sym} 530 -60 0 1 {name=p6 lab=Vin-
}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 30 -40 0 0 {name=M1
L=1u
W=16u
nf=8
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 75 -160 0 1 {name=M3
L=2u
W=28u
nf=14
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_05v0
spiceprefix=X
}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 150 100 0 0 {name=M5b
L=1.25u
W=12u
nf=8
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 150 190 0 0 {name=M5a
L=1.25u
W=6u
nf=4
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {symbols/ppolyf_u_1k_6p0.sym} -120 50 0 0 {name=R1
W=2e-6
L=240e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -120 140 0 0 {name=R2
W=2e-6
L=80e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -120 240 0 0 {name=R3
W=2e-6
L=80e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {ipin.sym} 170 270 0 1 {name=p1 lab=GND
}
C {lab_pin.sym} -20 -160 0 0 {name=p3 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 360 -160 0 1 {name=p4 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 120 -40 0 1 {name=p7 sig_type=std_logic lab=GND}
C {lab_pin.sym} 220 -40 0 0 {name=p8 sig_type=std_logic lab=GND}
C {lab_pin.sym} 240 100 0 1 {name=p9 sig_type=std_logic lab=GND}
C {lab_pin.sym} 240 190 0 1 {name=p10 sig_type=std_logic lab=GND}
C {lab_pin.sym} -120 -60 0 0 {name=p11 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -120 290 0 1 {name=p12 sig_type=std_logic lab=GND}
C {lab_pin.sym} -140 50 0 0 {name=p13 sig_type=std_logic lab=GND}
C {lab_pin.sym} -140 140 0 0 {name=p14 sig_type=std_logic lab=GND}
C {lab_pin.sym} -140 240 0 0 {name=p15 sig_type=std_logic lab=GND}
C {opin.sym} 440 -90 0 0 {name=p16 lab=Vout
}
C {symbols/cap_nmos_06v0_b.sym} -220 -30 1 0 {name=C1
W=37e-6
L=37e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=1}
C {lab_pin.sym} -250 -30 0 0 {name=l1 sig_type=std_logic lab=GND}
C {symbols/cap_nmos_06v0_b.sym} -220 100 1 0 {name=C2
W=37e-6
L=37e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=1}
C {lab_pin.sym} -250 100 0 0 {name=l2 sig_type=std_logic lab=GND}
C {symbols/cap_nmos_06v0_b.sym} -220 190 1 0 {name=C3
W=37e-6
L=37e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=1}
C {lab_pin.sym} -250 190 0 0 {name=l3 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -120 450 0 0 {name=RD1
W=2e-6
L=80e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -120 420 0 0 {name=l4 sig_type=std_logic lab=GND}
C {lab_pin.sym} -120 480 0 0 {name=l5 sig_type=std_logic lab=GND}
C {lab_pin.sym} -140 450 0 0 {name=l6 sig_type=std_logic lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 40 450 0 0 {name=MD1
L=1.25u
W=2u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 60 420 0 1 {name=l7 sig_type=std_logic lab=GND}
C {lab_pin.sym} 20 450 0 0 {name=l8 sig_type=std_logic lab=GND}
C {lab_pin.sym} 60 480 0 1 {name=l9 sig_type=std_logic lab=GND}
C {lab_pin.sym} 60 450 0 1 {name=l10 sig_type=std_logic lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 160 450 0 0 {name=MD2
L=1.25u
W=2u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 180 420 0 1 {name=l11 sig_type=std_logic lab=GND}
C {lab_pin.sym} 140 450 0 0 {name=l12 sig_type=std_logic lab=GND}
C {lab_pin.sym} 180 480 0 1 {name=l13 sig_type=std_logic lab=GND}
C {lab_pin.sym} 180 450 0 1 {name=l14 sig_type=std_logic lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 280 450 0 0 {name=MD3
L=1.25u
W=2u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 300 420 0 1 {name=l15 sig_type=std_logic lab=GND}
C {lab_pin.sym} 260 450 0 0 {name=l16 sig_type=std_logic lab=GND}
C {lab_pin.sym} 300 480 0 1 {name=l17 sig_type=std_logic lab=GND}
C {lab_pin.sym} 300 450 0 1 {name=l18 sig_type=std_logic lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 400 450 0 0 {name=MD4
L=1.25u
W=2u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 420 420 0 1 {name=l19 sig_type=std_logic lab=GND}
C {lab_pin.sym} 380 450 0 0 {name=l20 sig_type=std_logic lab=GND}
C {lab_pin.sym} 420 480 0 1 {name=l21 sig_type=std_logic lab=GND}
C {lab_pin.sym} 420 450 0 1 {name=l22 sig_type=std_logic lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 520 450 0 0 {name=MD5
L=1.25u
W=2u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 540 420 0 1 {name=l23 sig_type=std_logic lab=GND}
C {lab_pin.sym} 500 450 0 0 {name=l24 sig_type=std_logic lab=GND}
C {lab_pin.sym} 540 480 0 1 {name=l25 sig_type=std_logic lab=GND}
C {lab_pin.sym} 540 450 0 1 {name=l26 sig_type=std_logic lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/nfet_05v0.sym} 640 450 0 0 {name=MD6
L=1.25u
W=2u
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 660 420 0 1 {name=l27 sig_type=std_logic lab=GND}
C {lab_pin.sym} 620 450 0 0 {name=l28 sig_type=std_logic lab=GND}
C {lab_pin.sym} 660 480 0 1 {name=l29 sig_type=std_logic lab=GND}
C {lab_pin.sym} 660 450 0 1 {name=l30 sig_type=std_logic lab=GND}
