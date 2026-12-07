#!/bin/bash
# Design Compiler on each arbiter variant (whole router_output_ctrl): area at 11 ns, delay at 1.2 ns.
A=$ROOT/arbiter_study; cd $WORK; mkdir -p dc; cd dc; cp $A/scripts/syn.tcl .
for v in A_ours B_scan C_fixed D_rr_always; do for per in 11.0 1.2; do
  VFILE=$A/rtl/$v.v PER=$per TAG=${v}_$per dc_shell -f syn.tcl > log_${v}_$per.txt 2>&1
done; done
{ echo "variant period_ns total_cell_area_um2 leaf_cells worst_slack_ns data_arrival_ns"
for v in A_ours B_scan C_fixed D_rr_always; do for per in 11.0 1.2; do
  echo "$v $per $(grep 'Total cell area' area_${v}_$per.rpt | awk '{print $NF}') $(grep 'Leaf Cell Count' qor_${v}_$per.rpt | awk '{print $NF}') $(grep -E 'slack \(' timing_${v}_$per.rpt | head -1 | awk '{print $(NF)}') $(grep 'data arrival time' timing_${v}_$per.rpt | head -1 | awk '{print $NF}')"
done; done; } > $A/results/synth_raw.txt
