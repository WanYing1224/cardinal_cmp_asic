set dw definition -builtin_only
read library /tools/PDK/NCSU45PDK/FreePDK45/osu_soc/lib/files/gscl45nm.lib -liberty -both
read design ./design/*.v -verilog -golden -root cardinal_cmp
read design ./netlist/cardinal_cmp.syn.v -verilog -revised -root cardinal_cmp
set flatten model -seq_constant -seq_redundant -latch_transparent -gated_clock
set mapping method -phase
set system mode lec
report unmapped points -summary
report unmapped points -type DFF -golden
exit -force
