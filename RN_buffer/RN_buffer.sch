v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 110 -290 180 -290 {lab=Vdd}
N -80 -50 110 -50 {lab=GND}
N -80 -290 110 -290 {lab=Vdd}
N 110 -60 110 -50 {lab=GND}
N -130 -260 -80 -260 {lab=#net1}
N -250 -200 -130 -200 {lab=#net2}
N -250 -290 -250 -260 {lab=Vdd}
N -250 -290 -80 -290 {lab=Vdd}
N -270 -230 -270 -190 {lab=GND}
N -270 -190 -100 -190 {lab=GND}
N -100 -230 -100 -190 {lab=GND}
N -290 -230 -270 -230 {lab=GND}
N -290 -50 -80 -50 {lab=GND}
N -30 -180 -30 -150 {lab=#net3}
N -70 -90 -30 -90 {lab=#net4}
N -190 -150 -70 -150 {lab=#net5}
N -230 -90 -190 -90 {lab=#net6}
N -340 -150 -230 -150 {lab=#net7}
N -380 -90 -340 -90 {lab=#net8}
N -500 -150 -380 -150 {lab=#net9}
N -500 -90 -500 -50 {lab=GND}
N -500 -50 -290 -50 {lab=GND}
N -520 -120 -520 -60 {lab=GND}
N -520 -60 -500 -60 {lab=GND}
N -520 -230 -520 -120 {lab=GND}
N -520 -230 -290 -230 {lab=GND}
N -360 -120 -360 -50 {lab=GND}
N -210 -120 -210 -50 {lab=GND}
N -50 -120 -50 -50 {lab=GND}
N -80 -200 -30 -200 {lab=#net3}
N -30 -200 -30 -180 {lab=#net3}
N -30 -230 -30 -200 {lab=#net3}
N 140 -290 140 -260 {lab=Vdd}
N 110 -60 200 -60 {lab=GND}
N 200 -100 200 -60 {lab=GND}
N 200 -190 200 -160 {lab=Vout}
N 200 -200 200 -190 {lab=Vout}
N 200 -190 230 -190 {lab=Vout}
N 140 -230 170 -230 {lab=Vdd}
N 170 -290 170 -230 {lab=Vdd}
N 140 -200 200 -200 {lab=Vout}
N 100 -200 140 -200 {lab=Vout}
N 100 -200 100 -160 {lab=Vout}
N 70 -160 100 -160 {lab=Vout}
N 70 -260 70 -220 {lab=Vdd}
N 70 -260 140 -260 {lab=Vdd}
N 70 -190 90 -190 {lab=Vdd}
N 90 -290 90 -190 {lab=Vdd}
N 30 -230 30 -190 {lab=#net3}
N -30 -230 100 -230 {lab=#net3}
N 180 -130 200 -130 {lab=Vout}
N 180 -170 180 -130 {lab=Vout}
N 180 -170 200 -170 {lab=Vout}
N 130 -170 180 -170 {lab=Vout}
N 130 -170 130 -120 {lab=Vout}
N 110 -120 130 -120 {lab=Vout}
N 90 -120 110 -120 {lab=Vout}
N 90 -120 90 -90 {lab=Vout}
N 90 -90 110 -90 {lab=Vout}
N 150 -90 260 -90 {lab=Vin}
N 260 -130 260 -90 {lab=Vin}
N 240 -130 260 -130 {lab=Vin}
N 330 -170 330 -80 {lab=GND}
N 330 -80 330 -50 {lab=GND}
N 330 -50 350 -50 {lab=GND}
N 200 -60 330 -60 {lab=GND}
N 170 -280 350 -280 {lab=Vdd}
N 330 -250 330 -170 {lab=GND}
N 330 -80 560 -80 {lab=GND}
N 330 -250 560 -250 {lab=GND}
N 350 -220 410 -220 {lab=#net10}
N 410 -280 460 -280 {lab=#net11}
N 460 -220 510 -220 {lab=#net12}
N 510 -280 580 -280 {lab=#net13}
N 580 -220 580 -110 {lab=Vin}
N 520 -50 580 -50 {lab=#net14}
N 460 -110 520 -110 {lab=#net15}
N 410 -50 460 -50 {lab=#net16}
N 350 -110 410 -110 {lab=#net17}
N 260 -130 580 -130 {lab=Vin}
N -80 -400 100 -400 {lab=Vdd}
N 100 -400 100 -290 {lab=Vdd}
N -390 -400 -390 -230 {lab=GND}
N -390 -400 -140 -400 {lab=GND}
N 0 -360 30 -360 {lab=#net3}
N 30 -360 30 -230 {lab=#net3}
N -390 -360 -60 -360 {lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 130 -90 0 1 {name=M1
L=1u
W=30u
nf=10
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
C {ipin.sym} 180 -290 0 1 {name=p1 lab=Vdd}
C {ipin.sym} 110 -50 0 1 {name=p2 lab=GND}
C {iopin.sym} 580 -150 0 0 {name=p3 lab=Vin}
C {iopin.sym} 230 -190 0 0 {name=p4 lab=Vout}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 120 -230 0 0 {name=M2
L=0.7u
W=8u
nf=4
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
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 220 -130 0 1 {name=M3
L=1u
W=30u
nf=10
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
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 50 -190 0 0 {name=M4
L=0.7u
W=8u
nf=4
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
C {symbols/ppolyf_u_1k_6p0.sym} 350 -250 0 0 {name=R11
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 410 -250 0 0 {name=R12
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 460 -250 0 0 {name=R13
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 510 -250 0 0 {name=R14
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 580 -250 0 0 {name=R15
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 350 -80 0 0 {name=R16
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 410 -80 0 0 {name=R17
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 460 -80 0 0 {name=R18
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 520 -80 0 0 {name=R19
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 580 -80 0 0 {name=R20
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -80 -230 0 0 {name=R1
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -130 -230 0 0 {name=R2
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -250 -230 0 0 {name=R3
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -30 -120 0 0 {name=R4
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -70 -120 0 1 {name=R5
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -190 -120 0 0 {name=R6
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -230 -120 0 1 {name=R7
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -340 -120 0 0 {name=R8
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -380 -120 0 1 {name=R9
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -500 -120 0 0 {name=R10
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/cap_nmos_06v0_b.sym} -110 -400 3 0 {name=C1
W=30e-6
L=30e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=1}
C {symbols/cap_nmos_06v0_b.sym} -30 -360 3 0 {name=C2
W=30e-6
L=30e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=1}
C {lab_pin.sym} -150 -230 0 0 {name=l1 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -500 100 0 0 {name=RD1
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -500 70 0 0 {name=l2 sig_type=std_logic lab=GND}
C {lab_pin.sym} -500 130 0 0 {name=l3 sig_type=std_logic lab=GND}
C {lab_pin.sym} -520 100 0 0 {name=l4 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -400 100 0 0 {name=RD2
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -400 70 0 0 {name=l5 sig_type=std_logic lab=GND}
C {lab_pin.sym} -400 130 0 0 {name=l6 sig_type=std_logic lab=GND}
C {lab_pin.sym} -420 100 0 0 {name=l7 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -300 100 0 0 {name=RD3
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -300 70 0 0 {name=l8 sig_type=std_logic lab=GND}
C {lab_pin.sym} -300 130 0 0 {name=l9 sig_type=std_logic lab=GND}
C {lab_pin.sym} -320 100 0 0 {name=l10 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -200 100 0 0 {name=RD4
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -200 70 0 0 {name=l11 sig_type=std_logic lab=GND}
C {lab_pin.sym} -200 130 0 0 {name=l12 sig_type=std_logic lab=GND}
C {lab_pin.sym} -220 100 0 0 {name=l13 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -100 100 0 0 {name=RD5
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -100 70 0 0 {name=l14 sig_type=std_logic lab=GND}
C {lab_pin.sym} -100 130 0 0 {name=l15 sig_type=std_logic lab=GND}
C {lab_pin.sym} -120 100 0 0 {name=l16 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} 0 100 0 0 {name=RD6
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} 0 70 0 0 {name=l17 sig_type=std_logic lab=dmy_open1}
C {lab_pin.sym} 0 130 0 0 {name=l18 sig_type=std_logic lab=dmy_open2}
C {lab_pin.sym} -20 100 0 0 {name=l19 sig_type=std_logic lab=GND}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 150 250 0 0 {name=MD1
L=0.7u
W=2u
nf=1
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
C {lab_pin.sym} 170 280 0 0 {name=l20 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 130 250 0 0 {name=l21 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 170 220 0 0 {name=l22 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 170 250 0 0 {name=l23 sig_type=std_logic lab=Vdd}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 250 250 0 0 {name=MD2
L=0.7u
W=2u
nf=1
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
C {lab_pin.sym} 270 280 0 0 {name=l24 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 230 250 0 0 {name=l25 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 270 220 0 0 {name=l26 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 270 250 0 0 {name=l27 sig_type=std_logic lab=Vdd}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 350 250 0 0 {name=MD3
L=1u
W=3u
nf=1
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
C {lab_pin.sym} 370 280 0 0 {name=l28 sig_type=std_logic lab=Vout}
C {lab_pin.sym} 330 250 0 0 {name=l29 sig_type=std_logic lab=Vout}
C {lab_pin.sym} 370 220 0 0 {name=l30 sig_type=std_logic lab=Vout}
C {lab_pin.sym} 370 250 0 0 {name=l31 sig_type=std_logic lab=Vout}
C {/foss/pdks/ciel/gf180mcu/versions/7b70722e33c03fcb5dabcf4d479fb0822d9251c9/gf180mcuD/libs.tech/xschem/symbols/pfet_05v0.sym} 450 250 0 0 {name=MD4
L=1u
W=3u
nf=1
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
C {lab_pin.sym} 470 280 0 0 {name=l32 sig_type=std_logic lab=Vout}
C {lab_pin.sym} 430 250 0 0 {name=l33 sig_type=std_logic lab=Vout}
C {lab_pin.sym} 470 220 0 0 {name=l34 sig_type=std_logic lab=Vout}
C {lab_pin.sym} 470 250 0 0 {name=l35 sig_type=std_logic lab=Vout}
C {noconn.sym} 0 70 0 0 {name=lNC1}
C {noconn.sym} 0 130 0 0 {name=lNC2}
