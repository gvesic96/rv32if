library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity TOP_RISCV is
   generic (DATA_WIDTH : positive := 32);
   port(
      -- ********* Globalna sinhronizacija ******************
      clk                 : in  std_logic;
      reset               : in  std_logic;
      -- ********* Interfejs ka Memoriji za instrukcije *****
      instr_mem_address_o : out std_logic_vector (31 downto 0);
      instr_mem_read_i    : in  std_logic_vector(31 downto 0);
      -- ********* Interfejs ka Memoriji za podatke *********
      data_mem_we_o       : out std_logic_vector(3 downto 0);
      data_mem_address_o  : out std_logic_vector(31 downto 0);
      data_mem_write_o    : out std_logic_vector(31 downto 0);
      data_mem_read_i     : in  std_logic_vector (31 downto 0));
end entity;

architecture structural of TOP_RISCV is
   signal instruction_s      : std_logic_vector(31 downto 0);
   signal mem_to_reg_s       : std_logic;
   signal alu_op_s           : std_logic_vector (4 downto 0);
   signal alu_src_b_s        : std_logic;
   signal alu_src_a_s        : STD_LOGIC;
   signal lui_sel_s          : STD_LOGIC;
   signal jal_sel_s          : STD_LOGIC;
   signal rd_we_s            : std_logic;
   signal branch_condition_s : std_logic;
   signal pc_next_sel_s      : std_logic;
   signal jalr_sel_s         : STD_LOGIC;
   signal data_src_sel_s     : STD_LOGIC;
   
   --fpu signali
   signal fpu_start_s         :  STD_LOGIC;
   signal fpu_op_sel_s        :  STD_LOGIC_VECTOR(1 downto 0);
   signal fpu_rdy_s           :  STD_LOGIC;
   signal fp_rd_we_s          :  STD_LOGIC;
   signal fp_mem_to_reg_s     : STD_LOGIC;
   signal fpu_fflags_s        : STD_LOGIC_VECTOR(4 downto 0);
        --signal za zaustavljanje rada PC-a
   signal pc_en_s             :  STD_LOGIC;
   
begin

   data_path_1 : entity work.data_path
      generic map (
         DATA_WIDTH => DATA_WIDTH)
      port map (
         clk                 => clk,
         reset               => reset,
         instr_mem_address_o => instr_mem_address_o,
         instr_mem_read_i    => instr_mem_read_i,
         instruction_o       => instruction_s,
         data_mem_address_o  => data_mem_address_o,
         data_mem_write_o    => data_mem_write_o,
         data_mem_read_i     => data_mem_read_i,
         mem_to_reg_i        => mem_to_reg_s,
         alu_op_i            => alu_op_s,
         pc_next_sel_i       => pc_next_sel_s,
         alu_src_b_i         => alu_src_b_s,
         alu_src_a_i         => alu_src_a_s,
         lui_sel_i           => lui_sel_s,
         jal_sel_i           => jal_sel_s,
         jalr_sel_i          => jalr_sel_s,
         rd_we_i             => rd_we_s,
         branch_condition_o  => branch_condition_s,
         fpu_start_i  => fpu_start_s,
         fpu_op_sel_i => fpu_op_sel_s,         
         fpu_rdy_o    => fpu_rdy_s,
         fpu_fflags_o => fpu_fflags_s,
         fp_rd_we_i   => fp_rd_we_s,
         fp_mem_to_reg_i => fp_mem_to_reg_s,
         data_src_sel_i => data_src_sel_s,
         pc_en_i      => pc_en_s
         );

   control_path_1 : entity work.control_path
      port map (
         clk                => clk,
         reset              => reset,
         instruction_i      => instruction_s,
         mem_to_reg_o       => mem_to_reg_s,
         alu_op_o           => alu_op_s,
         pc_next_sel_o      => pc_next_sel_s,
         alu_src_b_o        => alu_src_b_s,
         alu_src_a_o        => alu_src_a_s,
         lui_sel_o          => lui_sel_s,
         jal_sel_o          => jal_sel_s,
         jalr_sel_o         => jalr_sel_s,
         rd_we_o            => rd_we_s,
         branch_condition_i => branch_condition_s,
         data_mem_we_o      => data_mem_we_o,
         fpu_start_o  => fpu_start_s,
         fpu_op_sel_o => fpu_op_sel_s,
         fpu_rdy_i    => fpu_rdy_s,
         fpu_fflags_i => fpu_fflags_s,
         fp_rd_we_o   => fp_rd_we_s,
         fp_mem_to_reg_o => fp_mem_to_reg_s,
         data_src_sel_o => data_src_sel_s,
         pc_en_o      => pc_en_s
         );
   --************************************


end architecture;


