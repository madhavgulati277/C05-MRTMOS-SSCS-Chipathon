v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -160 -50 -160 -40 {lab=#net1}
N -100 -40 -30 -40 {lab=#net1}
N -100 -40 -100 0 {lab=#net1}
N -160 -70 -150 -70 {lab=GND}
N -30 -70 -20 -70 {lab=GND}
N -100 30 -90 30 {lab=GND}
N -100 60 -100 70 {lab=GND}
N -90 30 -90 70 {lab=GND}
N -100 70 -90 70 {lab=GND}
N -30 -40 -20 -40 {lab=#net1}
N -170 -160 -160 -160 {lab=Vdd}
N -170 -190 -170 -160 {lab=Vdd}
N -170 -190 -160 -190 {lab=Vdd}
N -20 -160 -10 -160 {lab=Vdd}
N -10 -190 -10 -160 {lab=Vdd}
N -20 -190 -10 -190 {lab=Vdd}
N -160 -120 -160 -100 {lab=#net2}
N -20 -120 -20 -100 {lab=Vout}
N -160 -210 -160 -190 {lab=Vdd}
N -90 -210 -20 -210 {lab=Vdd}
N -20 -210 -20 -190 {lab=Vdd}
N -110 -160 -60 -160 {lab=#net2}
N -110 -160 -110 -120 {lab=#net2}
N -160 -120 -110 -120 {lab=#net2}
N 20 -70 50 -70 {lab=Vin-}
N -20 -120 30 -120 {lab=Vout}
N -90 -250 -90 -210 {lab=Vdd}
N -240 -70 -200 -70 {lab=Vin+}
N -190 30 -140 30 {lab=#net3}
N -150 -40 -100 -40 {lab=#net1}
N -160 -40 -150 -40 {lab=#net1}
N -120 -160 -110 -160 {lab=#net2}
N -160 -130 -160 -120 {lab=#net2}
N -20 -130 -20 -120 {lab=Vout}
N -160 -210 -90 -210 {lab=Vdd}
N 30 -120 90 -120 {lab=Vout}
N -670 40 -670 50 {lab=#net3}
N -760 20 -670 20 {lab=#net3}
N -160 -330 -160 -290 {lab=Vdd}
N -160 -330 -70 -330 {lab=Vdd}
N -70 -330 -70 -320 {lab=Vdd}
N -300 -70 -280 -70 {lab=Vin+}
N -280 -70 -240 -70 {lab=Vin+}
N -670 50 -670 60 {lab=#net3}
N -460 -260 -140 -260 {lab=Vdd}
N -450 -70 -430 -70 {lab=Vin+}
N 180 -70 220 -70 {lab=Vin-}
N 260 -70 280 -70 {lab=Vin-}
N 220 -70 260 -70 {lab=Vin-}
N 280 -70 350 -70 {lab=Vin-}
N 50 -70 180 -70 {lab=Vin-}
N -20 -210 280 -210 {lab=Vdd}
N 280 -210 280 -150 {lab=Vdd}
N -670 -260 -670 -120 {lab=Vdd}
N -670 -60 -670 40 {lab=#net3}
N -430 -200 -430 -70 {lab=Vin+}
N 280 -90 280 -70 {lab=Vin-}
N -670 -260 -460 -260 {lab=Vdd}
N -670 30 -190 30 {lab=#net3}
N -430 -70 -300 -70 {lab=Vin+}
N -160 -290 -160 -260 {lab=Vdd}
N -140 -260 -90 -260 {lab=Vdd}
N -90 -260 -90 -250 {lab=Vdd}
C {symbols/nfet_05v0.sym} -120 30 0 0 {name=M3
L=1.2u
W=16u
nf=8
m=2
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {symbols/nfet_05v0.sym} -180 -70 0 0 {name=M2
L=1u
W=7.52u
nf=4
m=4
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {symbols/pfet_05v0.sym} -140 -160 0 1 {name=M5
L=2u
W=17u
nf=10
m=2
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_05v0
spiceprefix=X
}
C {symbols/cap_nmos_06v0_b.sym} -790 20 3 0 {name=C3
W=30e-6
L=30e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=1}
C {symbols/cap_nmos_06v0_b.sym} -70 -290 2 0 {name=C4
W=30e-6
L=30e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=1}
C {lab_pin.sym} -70 -260 0 1 {name=p20 sig_type=std_logic lab=GND}
C {lab_pin.sym} -820 20 0 0 {name=p4 sig_type=std_logic lab=GND}
C {lab_pin.sym} -30 -70 0 0 {name=p15 sig_type=std_logic lab=GND}
C {lab_pin.sym} -150 -70 0 1 {name=p16 sig_type=std_logic lab=GND}
C {opin.sym} 90 -120 0 0 {name=p9 lab=Vout
}
C {symbols/nfet_05v0.sym} 0 -70 0 1 {name=M1
L=1u
W=7.52u
nf=4
m=4
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_05v0
spiceprefix=X
}
C {ipin.sym} -450 -70 0 0 {name=p11 lab=Vin+}
C {ipin.sym} 350 -70 0 1 {name=p12 lab=Vin-}
C {symbols/pfet_05v0.sym} -40 -160 0 0 {name=M4
L=2u
W=17u
nf=10
m=2
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 280 -10 0 1 {name=p13 sig_type=std_logic lab=GND}
C {ipin.sym} -160 -300 0 0 {name=p1 lab=Vdd}
C {ipin.sym} -90 70 0 0 {name=p6 lab=GND}
C {lab_pin.sym} -690 90 0 0 {name=p18 sig_type=std_logic lab=GND}
C {lab_pin.sym} -670 120 0 0 {name=p74 sig_type=std_logic lab=GND}
C {lab_pin.sym} -690 -90 0 0 {name=p2 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -670 90 0 0 {name=R2
W=2e-6
L=80e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -670 -90 0 0 {name=R7
W=2e-6
L=240e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -430 -230 0 0 {name=R1
W=2e-6
L=3200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} -430 -40 0 0 {name=R3
W=2e-6
L=4800e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -430 -10 0 0 {name=p3 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} 280 -120 0 0 {name=R4
W=2e-6
L=3200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k_6p0.sym} 280 -40 0 0 {name=R5
W=2e-6
L=4800e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} 260 -40 0 0 {name=p5 sig_type=std_logic lab=GND}
C {lab_pin.sym} 260 -120 0 0 {name=p7 sig_type=std_logic lab=GND}
C {lab_pin.sym} -450 -40 0 0 {name=p8 sig_type=std_logic lab=GND}
C {lab_pin.sym} -450 -230 0 0 {name=p10 sig_type=std_logic lab=GND}
C {symbols/nfet_05v0.sym} -700 300 0 0 {name=MD1
L=1u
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
C {lab_pin.sym} -720 300 0 0 {name=l1 sig_type=std_logic lab=GND}
C {lab_pin.sym} -680 270 0 1 {name=l2 sig_type=std_logic lab=GND}
C {lab_pin.sym} -680 330 0 1 {name=l3 sig_type=std_logic lab=GND}
C {lab_pin.sym} -680 300 0 1 {name=l4 sig_type=std_logic lab=GND}
C {symbols/nfet_05v0.sym} -560 300 0 0 {name=MD2
L=1u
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
C {lab_pin.sym} -580 300 0 0 {name=l5 sig_type=std_logic lab=GND}
C {lab_pin.sym} -540 270 0 1 {name=l6 sig_type=std_logic lab=GND}
C {lab_pin.sym} -540 330 0 1 {name=l7 sig_type=std_logic lab=GND}
C {lab_pin.sym} -540 300 0 1 {name=l8 sig_type=std_logic lab=GND}
C {symbols/pfet_05v0.sym} -420 300 0 0 {name=MD3
L=1u
W=1.75u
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
C {lab_pin.sym} -440 300 0 0 {name=l9 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -400 270 0 1 {name=l10 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -400 330 0 1 {name=l11 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -400 300 0 1 {name=l12 sig_type=std_logic lab=Vdd}
C {symbols/pfet_05v0.sym} -280 300 0 0 {name=MD4
L=1u
W=1.75u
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
C {lab_pin.sym} -300 300 0 0 {name=l13 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -260 270 0 1 {name=l14 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -260 330 0 1 {name=l15 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} -260 300 0 1 {name=l16 sig_type=std_logic lab=Vdd}
C {symbols/ppolyf_u_1k_6p0.sym} -700 450 0 0 {name=RD1
W=2e-6
L=20e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -700 420 0 0 {name=l17 sig_type=std_logic lab=GND}
C {lab_pin.sym} -720 450 0 0 {name=l18 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -580 450 0 0 {name=RD2
W=2e-6
L=20e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -580 420 0 0 {name=l19 sig_type=std_logic lab=GND}
C {lab_pin.sym} -600 450 0 0 {name=l20 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -460 450 0 0 {name=RD3
W=2e-6
L=20e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -460 420 0 0 {name=l21 sig_type=std_logic lab=GND}
C {lab_pin.sym} -480 450 0 0 {name=l22 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -340 450 0 0 {name=RD4
W=2e-6
L=20e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -340 420 0 0 {name=l23 sig_type=std_logic lab=GND}
C {lab_pin.sym} -360 450 0 0 {name=l24 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -700 580 0 0 {name=RD5
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -700 550 0 0 {name=l25 sig_type=std_logic lab=GND}
C {lab_pin.sym} -700 610 0 0 {name=l26 sig_type=std_logic lab=GND}
C {lab_pin.sym} -720 580 0 0 {name=l27 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -580 580 0 0 {name=RD6
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -580 550 0 0 {name=l28 sig_type=std_logic lab=GND}
C {lab_pin.sym} -580 610 0 0 {name=l29 sig_type=std_logic lab=GND}
C {lab_pin.sym} -600 580 0 0 {name=l30 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -460 580 0 0 {name=RD7
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -460 550 0 0 {name=l31 sig_type=std_logic lab=GND}
C {lab_pin.sym} -460 610 0 0 {name=l32 sig_type=std_logic lab=GND}
C {lab_pin.sym} -480 580 0 0 {name=l33 sig_type=std_logic lab=GND}
C {symbols/ppolyf_u_1k_6p0.sym} -340 580 0 0 {name=RD8
W=2e-6
L=200e-6
model=ppolyf_u_1k_6p0
spiceprefix=X
m=1}
C {lab_pin.sym} -340 550 0 0 {name=l34 sig_type=std_logic lab=GND}
C {lab_pin.sym} -340 610 0 0 {name=l35 sig_type=std_logic lab=GND}
C {lab_pin.sym} -360 580 0 0 {name=l36 sig_type=std_logic lab=GND}
C {noconn.sym} -700 480 0 0 {name=lNC1}
C {noconn.sym} -580 480 0 0 {name=lNC2}
C {noconn.sym} -460 480 0 0 {name=lNC3}
C {noconn.sym} -340 480 0 0 {name=lNC4}
