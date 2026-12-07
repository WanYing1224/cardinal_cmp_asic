#!/bin/bash
# Unit-level sweep: one router_output_ctrl, 5 requesters, identical random traffic for every variant.
A=$ROOT/arbiter_study; cd $WORK; mkdir -p unit; cd unit; : > $A/results/unit_raw.txt
declare -A SC
SC[1]="+P4=100"; SC[2]="+P4=300"; SC[3]="+P0=300 +P4=300"; SC[4]="+P0=20 +P1=20 +P2=20 +P3=20 +P4=20"
SC[5]="+P0=100 +P1=100 +P2=100 +P3=100 +P4=100"; SC[6]="+P0=190 +P1=190 +P2=190 +P3=190 +P4=190"
SC[7]="+P0=500 +P1=100 +P2=100 +P3=100 +P4=100"; SC[8]="+P0=100 +P1=100 +P2=100 +P3=100 +P4=100 +RDY=50"
SC[9]="+P0=1000 +P1=1000 +P2=1000 +P3=1000 +P4=1000 +CYC=5000"
for v in A_ours B_scan C_fixed D_rr_always; do for s in 1 2 3 4 5 6 7 8 9; do
  xrun -q -sv $A/rtl/$v.v $A/tb/tb_arb.v -top tb_arb -timescale 1ns/10ps +V=$v +S=S$s ${SC[$s]} -access +r 2>&1 | grep -E "RESULT|\*E|\*F" >> $A/results/unit_raw.txt
done; done
