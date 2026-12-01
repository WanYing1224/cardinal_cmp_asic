set dw definition -builtin_only
read library /tools/PDK/NCSU45PDK/FreePDK45/osu_soc/lib/files/gscl45nm.lib -liberty -both
read design ./design/*.v -verilog -golden -root cardinal_cmp
read design ./netlist/cardinal_cmp.syn.v -verilog -revised -root cardinal_cmp
set flatten model -seq_constant -seq_redundant -seq_merge -seq_constant_effort high -seq_constant_feedback
set system mode lec
add compared points /mesh/ROW[0].COL[0].u_router_node/u_in_pe/buf_odd_full_reg -golden
compare
report compare data -summary
report compare data -class nonequivalent
exit -force