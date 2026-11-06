library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity control_path is
   port (clk                : in  std_logic;
         reset              : in  std_logic;
         -- ********* Interfejs za prihvat instrukcije iz datapath-a*********
         instruction_i      : in  std_logic_vector (31 downto 0);
         -- ********* Kontrolni intefejs ************************************* 
         mem_to_reg_o       : out std_logic;
         fp_mem_to_reg_o    : out STD_LOGIC;
         alu_op_o           : out std_logic_vector(4 downto 0);
         pc_next_sel_o      : out  std_logic;         
         alu_src_b_o        : out std_logic;
         alu_src_a_o        : out STD_LOGIC;
         lui_sel_o          : out STD_LOGIC;
         jal_sel_o          : out STD_LOGIC;
         jalr_sel_o         : out STD_LOGIC;
         rd_we_o            : out std_logic;
         fpu_op_sel_o       : out STD_LOGIC_VECTOR(1 downto 0);
         fpu_start_o        : out STD_LOGIC;
         fp_rd_we_o         : out STD_LOGIC;
         pc_en_o            : out STD_LOGIC;
         data_src_sel_o     : out STD_LOGIC;
         --********** Ulazni Statusni interfejs **************************************
         fpu_rdy_i          : in STD_LOGIC;
         branch_condition_i : in  std_logic;
         fpu_fflags_i       : in STD_LOGIC_VECTOR(4 downto 0);
         --********** Izlazni Statusni interfejs **************************************
         data_mem_we_o      : out std_logic_vector(3 downto 0)
         );
end entity;


architecture behavioral of control_path is
   signal alu_2bit_op_s : std_logic_vector(1 downto 0);
   signal data_mem_we_s : std_logic;
   signal branch_s: std_logic;
   signal jal_sel_s : STD_LOGIC;
   --invertovan reset signal potreban za rad FPUa
   signal reset_inv_s : STD_LOGIC;
begin

   --pc_next_sel_o <= (branch_s and branch_condition_i) or jal_sel_s;
   
   --Proces koji odredjuje koja vrednost se pusta u PC u slucaju Branch instrukcija ili JAL instrukcije
   --jedno AND kolo i jedno OR kolo
   process (branch_condition_i, branch_s, jal_sel_s)is
   begin
      pc_next_sel_o <= '0';
      if ((branch_s = '1' and branch_condition_i = '1') or jal_sel_s = '1') then
         pc_next_sel_o <= '1';
      end if;
   end process;      
   
   --------------------------------------------------
   -------DODATAK ZA PODRSKU RADA FPUa---------------
   
   reset_inv_s <= not reset;
   
   fpu_ctrl: entity work.fpu_controller
        port map(clk => clk,
                 rst => reset_inv_s,
                 fpu_rdy_i => fpu_rdy_i,
                 opcode_i => instruction_i(6 downto 0),
                 fpu_start_o => fpu_start_o,
                 fp_rd_we_o  => fp_rd_we_o,
                 fp_mem_to_reg_o => fp_mem_to_reg_o,
                 pc_en_o => pc_en_o
        );

    fpu_dec: entity work.fpu_decoder
        port map(opcode_i => instruction_i(6 downto 0),
                 funct5_i => instruction_i(31 downto 27),
                 rm_i => instruction_i(14 downto 12),
                 fmt_i => instruction_i(26 downto 25),
                 fpu_op_sel_o => fpu_op_sel_o
        );

   
   
   ----------------------------------------------------------------------------------------------
   ------- dodatak za kontrolne statusne registre - Control Status Register (CSR) ---------------
   
   csr_unit: entity work.csr_unit
        port map(clk => clk,
                 rst => reset,
                 fflags_i => fpu_fflags_i
        );
   
   
   --**********************************************           
   --Control path za RV32I implementaciju procesora
                    
   ctrl_dec : entity work.ctrl_decoder(behavioral)
      port map(
         opcode_i      => instruction_i(6 downto 0),
         branch_o      => branch_s,
         mem_to_reg_o  => mem_to_reg_o,
         data_mem_we_o => data_mem_we_s,
         data_src_sel_o => data_src_sel_o,
         alu_src_b_o   => alu_src_b_o,
         alu_src_a_o   => alu_src_a_o,
         lui_sel_o     => lui_sel_o,
         jal_sel_o     => jal_sel_s,
         jalr_sel_o    => jalr_sel_o,
         rd_we_o       => rd_we_o,
         alu_2bit_op_o => alu_2bit_op_s);

   alu_dec : entity work.alu_decoder(behavioral)
      port map(
         alu_2bit_op_i => alu_2bit_op_s,
         funct3_i      => instruction_i(14 downto 12),
         funct7_i      => instruction_i(31 downto 25),
         alu_op_o      => alu_op_o);

   --***************Izlazi************************
   data_mem_we_o <= (others => (data_mem_we_s));
   jal_sel_o     <= jal_sel_s;

end architecture;

