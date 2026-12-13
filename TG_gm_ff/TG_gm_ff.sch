v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 80 -150 80 -110 {lab=#net1}
N 80 -50 80 10 {lab=#net2}
N 80 10 180 10 {lab=#net2}
N 180 10 180 20 {lab=#net2}
N 300 -50 300 10 {lab=#net2}
N 180 10 300 10 {lab=#net2}
N 180 20 180 40 {lab=#net2}
N 80 -80 300 -80 {lab=GND}
N 80 -240 80 -210 {lab=VDD}
N 300 -240 300 -210 {lab=VDD}
N 80 -240 300 -240 {lab=VDD}
N 60 -180 80 -180 {lab=VDD}
N 60 -220 60 -180 {lab=VDD}
N 60 -220 80 -220 {lab=VDD}
N 300 -180 320 -180 {lab=VDD}
N 320 -220 320 -180 {lab=VDD}
N 300 -220 320 -220 {lab=VDD}
N 120 -180 260 -180 {lab=#net1}
N 140 -180 140 -130 {lab=#net1}
N 80 -130 140 -130 {lab=#net1}
N 180 70 200 70 {lab=GND}
N 200 70 200 120 {lab=GND}
N 180 100 180 120 {lab=GND}
N 180 120 180 140 {lab=GND}
N 180 120 200 120 {lab=GND}
N 20 70 140 70 {lab=ext_bias}
N -200 20 -20 20 {lab=ext_bias}
N -20 100 -20 130 {lab=GND}
N -20 20 40 20 {lab=ext_bias}
N 40 20 40 70 {lab=ext_bias}
N 300 -150 300 -110 {lab=Vout}
N 190 -300 190 -240 {lab=VDD}
N 300 -130 360 -130 {lab=Vout}
N -40 70 -20 70 {lab=GND}
N -40 70 -40 110 {lab=GND}
N -40 110 -20 110 {lab=GND}
N -20 130 180 130 {lab=GND}
N -200 20 -200 40 {lab=ext_bias}
N -20 20 -20 40 {lab=ext_bias}
N 190 -80 190 -20 {lab=GND}
N 60 -20 60 130 {lab=GND}
N -270 20 -200 20 {lab=ext_bias}
N 190 -350 190 -300 {lab=VDD}
N 190 -370 190 -350 {lab=VDD}
N 120 -370 190 -370 {lab=VDD}
N 60 -20 190 -20 {lab=GND}
C {ipin.sym} -200 40 0 1 {name=p4 lab=ext_bias}
C {symbols/cap_nmos_06v0_b.sym} -270 50 0 1 {name=C3
W=30e-6
L=30e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=4}
C {lab_pin.sym} -270 80 0 0 {name=p20 sig_type=std_logic lab=GND}
C {symbols/cap_nmos_06v0_b.sym} 120 -340 0 1 {name=C1
W=30e-6
L=30e-6
model=cap_nmos_06v0_b
spiceprefix=X
m=4}
C {lab_pin.sym} 120 -310 0 0 {name=p2 sig_type=std_logic lab=GND}
C {symbols/nfet_05v0.sym} 160 70 0 0 {name=M7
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
C {symbols/nfet_05v0.sym} 320 -80 0 1 {name=M8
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
C {symbols/pfet_05v0.sym} 100 -180 0 1 {name=M9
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
C {symbols/nfet_05v0.sym} 0 70 0 1 {name=M5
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
C {symbols/nfet_05v0.sym} 60 -80 0 0 {name=M1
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
C {symbols/pfet_05v0.sym} 280 -180 0 0 {name=M2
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
C {ipin.sym} 40 -80 0 0 {name=p7 lab=Vin+}
C {ipin.sym} 340 -80 0 1 {name=p8 lab=Vin-}
C {ipin.sym} 180 140 0 0 {name=p1 lab=GND}
C {ipin.sym} 190 -340 0 1 {name=p5 lab=VDD}
C {opin.sym} 360 -130 0 0 {name=p3 lab=Vout}
C {symbols/nfet_05v0.sym} -270 300 0 0 {name=MD1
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
C {lab_pin.sym} -290 300 0 0 {name=l1 sig_type=std_logic lab=GND}
C {lab_pin.sym} -250 270 0 1 {name=l2 sig_type=std_logic lab=GND}
C {lab_pin.sym} -250 330 0 1 {name=l3 sig_type=std_logic lab=GND}
C {lab_pin.sym} -250 300 0 1 {name=l4 sig_type=std_logic lab=GND}
C {symbols/nfet_05v0.sym} -130 300 0 0 {name=MD2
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
C {lab_pin.sym} -150 300 0 0 {name=l5 sig_type=std_logic lab=GND}
C {lab_pin.sym} -110 270 0 1 {name=l6 sig_type=std_logic lab=GND}
C {lab_pin.sym} -110 330 0 1 {name=l7 sig_type=std_logic lab=GND}
C {lab_pin.sym} -110 300 0 1 {name=l8 sig_type=std_logic lab=GND}
C {symbols/nfet_05v0.sym} 10 300 0 0 {name=MD3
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
C {lab_pin.sym} -10 300 0 0 {name=l9 sig_type=std_logic lab=GND}
C {lab_pin.sym} 30 270 0 1 {name=l10 sig_type=std_logic lab=GND}
C {lab_pin.sym} 30 330 0 1 {name=l11 sig_type=std_logic lab=GND}
C {lab_pin.sym} 30 300 0 1 {name=l12 sig_type=std_logic lab=GND}
C {symbols/pfet_05v0.sym} 150 300 0 0 {name=MD4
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
model=pfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 130 300 0 0 {name=l13 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 170 270 0 1 {name=l14 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 170 330 0 1 {name=l15 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 170 300 0 1 {name=l16 sig_type=std_logic lab=VDD}
C {symbols/pfet_05v0.sym} 290 300 0 0 {name=MD5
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
model=pfet_05v0
spiceprefix=X
}
C {lab_pin.sym} 270 300 0 0 {name=l17 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 310 270 0 1 {name=l18 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 310 330 0 1 {name=l19 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 310 300 0 1 {name=l20 sig_type=std_logic lab=VDD}
