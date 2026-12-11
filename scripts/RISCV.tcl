#process for getting script file directory
variable dispScriptFile [file normalize [info script]]
proc getScriptDirectory {} {
    variable dispScriptFile
    set scriptFolder [file dirname $dispScriptFile]
    return $scriptFolder
}

#change working directory to script file directory
cd [getScriptDirectory]
#set project directory
set projectDir ../.\/RV32IF/RISCV_project

file mkdir $projectDir

# MAKE A PROJECT
create_project RISCV_project $projectDir -part xc7z010clg400-1 -force
set_property board_part digilentinc.com:zybo-z7-10:part0:1.2 [current_project]

#adding RISC-V RV32I processor
add_files -norecurse ../src/vhdl/rv32if/TOP_RISCV.vhd 
add_files -norecurse ../src/vhdl/rv32if/control_path/alu_decoder.vhd 
add_files -norecurse ../src/vhdl/rv32if/data_path/immediate.vhd 
add_files -norecurse ../src/vhdl/rv32if/data_path/ALU_simple.vhd 
add_files -norecurse ../src/vhdl/rv32if/data_path/register_bank.vhd 
add_files -norecurse ../src/vhdl/rv32if/control_path/control_path.vhd 
add_files -norecurse ../src/vhdl/rv32if/control_path/ctrl_decoder.vhd 
add_files -norecurse ../src/vhdl/rv32if/data_path/data_path.vhd
add_files -norecurse ../src/vhdl/rv32if/packages/alu_ops_pkg.vhd 
add_files -norecurse ../src/vhdl/rv32if/packages/txt_util.vhd
add_files -norecurse ../src/vhdl/rv32if/control_path/fpu_controller.vhd 
add_files -norecurse ../src/vhdl/rv32if/control_path/fpu_decoder.vhd 

#adding csr unit for handling fflags
add_files -norecurse ../src/vhdl/rv32if/control_path/csr_unit.vhd 

#fpu top files
add_files -norecurse ../src/vhdl/fpu/design/fpu.vhd
add_files -norecurse ../src/vhdl/fpu/design/operation_dec.vhd

#fp_add files
add_files -norecurse ../src/vhdl/fpu/design/add_module.vhd
add_files -norecurse ../src/vhdl/fpu/design/control_path_add.vhd
add_files -norecurse ../src/vhdl/fpu/design/data_path_add.vhd
add_files -norecurse ../src/vhdl/fpu/design/big_alu.vhd
add_files -norecurse ../src/vhdl/fpu/design/small_alu.vhd
add_files -norecurse ../src/vhdl/fpu/design/d_reg.vhd
add_files -norecurse ../src/vhdl/fpu/design/fract_extender.vhd
add_files -norecurse ../src/vhdl/fpu/design/incr_decr.vhd
add_files -norecurse ../src/vhdl/fpu/design/mux2on1.vhd
add_files -norecurse ../src/vhdl/fpu/design/shift_reg_d0.vhd
add_files -norecurse ../src/vhdl/fpu/design/rounding_block.vhd

#BIAS ADJUSTMENT BLOCK
add_files -norecurse ../src/vhdl/fpu/design/bias_adjustment_block.vhd

#fp_mul files
add_files -norecurse ../src/vhdl/fpu/design/fp_mul.vhd
add_files -norecurse ../src/vhdl/fpu/design/control_path_fp_mul.vhd
add_files -norecurse ../src/vhdl/fpu/design/data_path_fp_mul.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_mul_big_alu.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_mul_big_alu_cp.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_mul_big_alu_dp.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_mul_ba_alu.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_mul_norm_block.vhd

#fp_div additional files
add_files -norecurse ../src/vhdl/fpu/design/fp_div.vhd
add_files -norecurse ../src/vhdl/fpu/design/control_path_fp_div.vhd
add_files -norecurse ../src/vhdl/fpu/design/data_path_fp_div.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_div_big_alu.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_div_big_alu_cp.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_div_big_alu_dp.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_div_ba_alu.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_div_ba_grs_gen.vhd
add_files -norecurse ../src/vhdl/fpu/design/fp_div_ba_preshift.vhd


update_compile_order -fileset sources_1
set_property SOURCE_SET sources_1 [get_filesets sim_1]
add_files -fileset sim_1 -norecurse ../src/tb/BRAM_byte_addressable.vhd
add_files -fileset sim_1 -norecurse ../src/tb/TOP_RISCV_tb.vhd
update_compile_order -fileset sim_1


