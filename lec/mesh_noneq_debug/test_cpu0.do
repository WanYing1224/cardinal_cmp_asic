set dw definition -builtin_only
read library /tools/PDK/NCSU45PDK/FreePDK45/osu_soc/lib/files/gscl45nm.lib -liberty -both
read design ./design/*.v -verilog -golden -root cardinal_cpu
read design ./netlist/cardinal_cmp.syn.v -verilog -revised -root cardinal_cpu_0
set flatten model -seq_constant -seq_redundant
add instance equivalences /id_ex_rf_byte_wr_en_reg[0] /id_ex_rf_byte_wr_en_reg[2] -golden
add instance equivalences /ex_wb_rf_byte_wr_en_reg[0] /ex_wb_rf_byte_wr_en_reg[2] -golden
add instance equivalences /id_ex_rf_byte_wr_en_reg[1] /id_ex_rf_byte_wr_en_reg[3] -golden
add instance equivalences /ex_wb_rf_byte_wr_en_reg[1] /ex_wb_rf_byte_wr_en_reg[3] -golden
add instance equivalences /id_ex_rf_byte_wr_en_reg[4] /id_ex_rf_byte_wr_en_reg[6] -golden
add instance equivalences /ex_wb_rf_byte_wr_en_reg[4] /ex_wb_rf_byte_wr_en_reg[6] -golden
add instance equivalences /id_ex_rf_byte_wr_en_reg[5] /id_ex_rf_byte_wr_en_reg[7] -golden
add instance equivalences /ex_wb_rf_byte_wr_en_reg[5] /ex_wb_rf_byte_wr_en_reg[7] -golden
add instance equivalences /id_ex_rB_data_reg[0] /id_ex_store_data_reg[0] -golden
add instance equivalences /id_ex_rB_data_reg[1] /id_ex_store_data_reg[1] -golden
add instance equivalences /id_ex_rB_data_reg[2] /id_ex_store_data_reg[2] -golden
add instance equivalences /id_ex_rB_data_reg[3] /id_ex_store_data_reg[3] -golden
add instance equivalences /id_ex_rB_data_reg[4] /id_ex_store_data_reg[4] -golden
add instance equivalences /id_ex_rB_data_reg[5] /id_ex_store_data_reg[5] -golden
add instance equivalences /id_ex_rB_data_reg[6] /id_ex_store_data_reg[6] -golden
add instance equivalences /id_ex_rB_data_reg[7] /id_ex_store_data_reg[7] -golden
add instance equivalences /id_ex_rB_data_reg[8] /id_ex_store_data_reg[8] -golden
add instance equivalences /id_ex_rB_data_reg[9] /id_ex_store_data_reg[9] -golden
add instance equivalences /id_ex_rB_data_reg[10] /id_ex_store_data_reg[10] -golden
add instance equivalences /id_ex_rB_data_reg[11] /id_ex_store_data_reg[11] -golden
add instance equivalences /id_ex_rB_data_reg[12] /id_ex_store_data_reg[12] -golden
add instance equivalences /id_ex_rB_data_reg[13] /id_ex_store_data_reg[13] -golden
add instance equivalences /id_ex_rB_data_reg[14] /id_ex_store_data_reg[14] -golden
add instance equivalences /id_ex_rB_data_reg[15] /id_ex_store_data_reg[15] -golden
add instance equivalences /id_ex_rB_data_reg[16] /id_ex_store_data_reg[16] -golden
add instance equivalences /id_ex_rB_data_reg[17] /id_ex_store_data_reg[17] -golden
add instance equivalences /id_ex_rB_data_reg[18] /id_ex_store_data_reg[18] -golden
add instance equivalences /id_ex_rB_data_reg[19] /id_ex_store_data_reg[19] -golden
add instance equivalences /id_ex_rB_data_reg[20] /id_ex_store_data_reg[20] -golden
add instance equivalences /id_ex_rB_data_reg[21] /id_ex_store_data_reg[21] -golden
add instance equivalences /id_ex_rB_data_reg[22] /id_ex_store_data_reg[22] -golden
add instance equivalences /id_ex_rB_data_reg[23] /id_ex_store_data_reg[23] -golden
add instance equivalences /id_ex_rB_data_reg[24] /id_ex_store_data_reg[24] -golden
add instance equivalences /id_ex_rB_data_reg[25] /id_ex_store_data_reg[25] -golden
add instance equivalences /id_ex_rB_data_reg[26] /id_ex_store_data_reg[26] -golden
add instance equivalences /id_ex_rB_data_reg[27] /id_ex_store_data_reg[27] -golden
add instance equivalences /id_ex_rB_data_reg[28] /id_ex_store_data_reg[28] -golden
add instance equivalences /id_ex_rB_data_reg[29] /id_ex_store_data_reg[29] -golden
add instance equivalences /id_ex_rB_data_reg[30] /id_ex_store_data_reg[30] -golden
add instance equivalences /id_ex_rB_data_reg[31] /id_ex_store_data_reg[31] -golden
add instance equivalences /id_ex_rB_data_reg[32] /id_ex_store_data_reg[32] -golden
add instance equivalences /id_ex_rB_data_reg[33] /id_ex_store_data_reg[33] -golden
add instance equivalences /id_ex_rB_data_reg[34] /id_ex_store_data_reg[34] -golden
add instance equivalences /id_ex_rB_data_reg[35] /id_ex_store_data_reg[35] -golden
add instance equivalences /id_ex_rB_data_reg[36] /id_ex_store_data_reg[36] -golden
add instance equivalences /id_ex_rB_data_reg[37] /id_ex_store_data_reg[37] -golden
add instance equivalences /id_ex_rB_data_reg[38] /id_ex_store_data_reg[38] -golden
add instance equivalences /id_ex_rB_data_reg[39] /id_ex_store_data_reg[39] -golden
add instance equivalences /id_ex_rB_data_reg[40] /id_ex_store_data_reg[40] -golden
add instance equivalences /id_ex_rB_data_reg[41] /id_ex_store_data_reg[41] -golden
add instance equivalences /id_ex_rB_data_reg[42] /id_ex_store_data_reg[42] -golden
add instance equivalences /id_ex_rB_data_reg[43] /id_ex_store_data_reg[43] -golden
add instance equivalences /id_ex_rB_data_reg[44] /id_ex_store_data_reg[44] -golden
add instance equivalences /id_ex_rB_data_reg[45] /id_ex_store_data_reg[45] -golden
add instance equivalences /id_ex_rB_data_reg[46] /id_ex_store_data_reg[46] -golden
add instance equivalences /id_ex_rB_data_reg[47] /id_ex_store_data_reg[47] -golden
add instance equivalences /id_ex_rB_data_reg[48] /id_ex_store_data_reg[48] -golden
add instance equivalences /id_ex_rB_data_reg[49] /id_ex_store_data_reg[49] -golden
add instance equivalences /id_ex_rB_data_reg[50] /id_ex_store_data_reg[50] -golden
add instance equivalences /id_ex_rB_data_reg[51] /id_ex_store_data_reg[51] -golden
add instance equivalences /id_ex_rB_data_reg[52] /id_ex_store_data_reg[52] -golden
add instance equivalences /id_ex_rB_data_reg[53] /id_ex_store_data_reg[53] -golden
add instance equivalences /id_ex_rB_data_reg[54] /id_ex_store_data_reg[54] -golden
add instance equivalences /id_ex_rB_data_reg[55] /id_ex_store_data_reg[55] -golden
add instance equivalences /id_ex_rB_data_reg[56] /id_ex_store_data_reg[56] -golden
add instance equivalences /id_ex_rB_data_reg[57] /id_ex_store_data_reg[57] -golden
add instance equivalences /id_ex_rB_data_reg[58] /id_ex_store_data_reg[58] -golden
add instance equivalences /id_ex_rB_data_reg[59] /id_ex_store_data_reg[59] -golden
add instance equivalences /id_ex_rB_data_reg[60] /id_ex_store_data_reg[60] -golden
add instance equivalences /id_ex_rB_data_reg[61] /id_ex_store_data_reg[61] -golden
add instance equivalences /id_ex_rB_data_reg[62] /id_ex_store_data_reg[62] -golden
add instance equivalences /id_ex_rB_data_reg[63] /id_ex_store_data_reg[63] -golden
add instance equivalences /id_ex_dmem_read_reg /id_ex_wb_src_sel_reg -golden
add instance equivalences /id_ex_imm_reg[8] /id_ex_ww_reg[0] -golden
add instance equivalences /id_ex_imm_reg[9] /id_ex_ww_reg[1] -golden
set system mode lec
report unmapped points -summary
add compared points -all
compare -effort light -threads 8
report compare data -summary
report compare data -class nonequivalent
report verification
exit -force
