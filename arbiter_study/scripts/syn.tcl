set lib /tools/PDK/NCSU45PDK/FreePDK45/osu_soc/lib/files
set search_path [list . $lib]
set target_library gscl45nm.db
set link_library [list * gscl45nm.db]
set vfile $::env(VFILE); set per $::env(PER); set tag $::env(TAG)
analyze -format sverilog $vfile
elaborate router_output_ctrl
current_design router_output_ctrl
link
create_clock -name clk -period $per [get_ports clk]
set_input_delay 0 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay 0 -clock clk [all_outputs]
compile_ultra
report_area > area_$tag.rpt
report_timing -max_paths 1 > timing_$tag.rpt
report_qor > qor_$tag.rpt
quit
