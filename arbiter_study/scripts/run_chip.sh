#!/bin/bash
# Full 16-node chip RTL regression with each arbiter swapped into design/router_output_ctrl.v.
A=$ROOT/arbiter_study; cd $WORK; mkdir -p chip; cd chip; : > $A/results/chip_raw.txt
for v in A_ours B_scan C_fixed D_rr_always; do
  rm -rf $v; mkdir $v
  rsync -a --exclude netlist --exclude pnr --exclude timingReports --exclude .git --exclude lec --exclude sta --exclude 'report*' --exclude dumps --exclude doc --exclude '*.zip' --exclude arbiter_study --exclude 'innovus_temp*' --exclude summaryReport --exclude clock_report $ROOT/ $v/
  cp $A/rtl/$v.v $v/design/router_output_ctrl.v
  ( cd $v; mkdir -p report dumps
    for t in cmp_test r2e_cpu r2f_comm r2g_addrmap r2h_blocking r2i_tight; do
      case $t in cmp_test) args="";; r2f_comm) args="PREFIX=tests/test_$t EXPECTED=tests/test_$t.expected UNORDERED=16:30";; *) args="PREFIX=tests/test_$t EXPECTED=tests/test_$t.expected";; esac
      make test $args > log_$t.txt 2>&1
      echo "$v|$t|$(grep -E 'TEST (PASSED|FAILED)' log_$t.txt | head -1)|$(grep 'node cycle counts' log_$t.txt | head -1 | sed 's/.*counts: //')" >> $A/results/chip_raw.txt
    done )
done
