----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/07/2026 11:02:35 PM
-- Design Name: 
-- Module Name: data_path_fp_div - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity data_path_fp_div is
    Generic ( WIDTH : positive := 32;
              WIDTH_EXP : positive := 8;
              WIDTH_FRACT : positive := 23;
              WIDTH_GRS : positive := 3
              --WIDTH_BA_RESULT : positive := 48
    );
    Port ( rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           op1 : in STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           op2 : in STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           res_sign : in STD_LOGIC;
           
           op1_q : out STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           op2_q : out STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           
           operands_en : in STD_LOGIC;
           exp_reg_en : in STD_LOGIC;
           exp_val : out STD_LOGIC_VECTOR(WIDTH_EXP+2-1 downto 0); --9bits wide
           sa_sel : in STD_LOGIC;
           bias_adj_sel : in STD_LOGIC;
           
           preshift_flag : in STD_LOGIC;
           --ba_en : in STD_LOGIC;
           ba_start : in STD_LOGIC;
           ba_rdy : out STD_LOGIC;
           
           mres_sel : in STD_LOGIC;
           
           norm_en : in STD_LOGIC;
           norm_ctrl : in STD_LOGIC_VECTOR(1 downto 0);
           norm_d0_fsm : in STD_LOGIC;
           
           mexp_sel : in STD_LOGIC;
           incr_decr_en : in STD_LOGIC;
           incr_decr_ctrl : in STD_LOGIC_VECTOR(1 downto 0);
           norm_exp : out STD_LOGIC_VECTOR(WIDTH_EXP-1 downto 0);
           
           round_en : in STD_LOGIC;
           round_rdy : out STD_LOGIC;
           round_carry : out STD_LOGIC;
           nx_flag : out STD_LOGIC;
           
           output_reg_en : in STD_LOGIC;
           
           result : out STD_LOGIC_VECTOR(WIDTH-1 downto 0));
end data_path_fp_div;

architecture Structural of data_path_fp_div is

    --signals inside datapath
    signal op1_s, op2_s : STD_LOGIC_VECTOR(WIDTH-1 downto 0);
    signal op1_exp_s, op2_exp_s : STD_LOGIC_VECTOR(WIDTH_EXP-1 downto 0);
    signal op1_fract_s, op2_fract_s : STD_LOGIC_VECTOR(WIDTH_FRACT-1 downto 0);
    signal sa_result_s : STD_LOGIC_VECTOR(WIDTH_EXP downto 0); --9bits
    signal exp_val_s : STD_LOGIC_VECTOR(WIDTH_EXP+2-1 downto 0);
    signal round_exp_out_s, round_exp_in_s, exp_s : STD_LOGIC_VECTOR(WIDTH_EXP-1 downto 0); --8bits
    signal op1_fract_ext_s, op2_fract_ext_s : STD_LOGIC_VECTOR(WIDTH_FRACT downto 0);
    
    
    signal norm_d_s, norm_q_s : STD_LOGIC_VECTOR(WIDTH_FRACT+WIDTH_GRS-1 downto 0);
    
    
    signal final_result_s : STD_LOGIC_VECTOR(WIDTH-1 downto 0);
    signal round_fract_out_s : STD_LOGIC_VECTOR(WIDTH_FRACT+WIDTH_GRS-1 downto 0);
    signal round_carry_s : STD_LOGIC;
    
    signal bias_adj_exp_s : STD_LOGIC_VECTOR(WIDTH_EXP+1 downto 0); --10 bits wide
    

    signal ba_result_s : STD_LOGIC_VECTOR(WIDTH_FRACT+WIDTH_GRS-1 downto 0); --26 bits in total

begin


    --ova dva signala su neophonda za ispravan rad FSMa, zbog liste osetljivosti
    op1_q <= op1_s;
    op2_q <= op2_s;
    
    
    op1_exp_s <= op1_s(WIDTH-2 downto WIDTH_FRACT);
    op2_exp_s <= op2_s(WIDTH-2 downto WIDTH_FRACT);
    
    op1_fract_s <= op1_s(WIDTH_FRACT-1 downto 0);
    op2_fract_s <= op2_s(WIDTH_FRACT-1 downto 0);

 


    exp_val <= exp_val_s;


    op1_reg: entity work.d_reg(Behavioral)
        generic map(WIDTH => WIDTH)
        port map(clk => clk,
                 rst => rst,
                 en => operands_en,
                 d => op1,
                 q => op1_s
        );

    op2_reg: entity work.d_reg(behavioral)
        generic map(WIDTH => WIDTH)
        port map(clk => clk,
                 rst => rst,
                 en => operands_en,
                 d => op2,
                 q => op2_s
        );


    small_alu: entity work.small_alu(Behavioral)
        generic map(WIDTH => WIDTH_EXP)
        port map(op1 => op1_exp_s,
                 op2 => op2_exp_s,
                 sel => sa_sel,
                 result => sa_result_s --9 bit wide
        );       
        
    bias_adjustment_b: entity work.bias_adjustment_block(Behavioral)
        generic map(WIDTH_EXP => WIDTH_EXP)
        port map(exp_i => sa_result_s,
                 sel_i => bias_adj_sel,
                 exp_o => bias_adj_exp_s --10 bits wide
        );
    
    
    
    exp_reg: entity work.d_reg(Behavioral)
        generic map(WIDTH => WIDTH_EXP+2) --10 bits wide register
        port map(clk => clk,
                 rst => rst,
                 en => exp_reg_en,
                 d => bias_adj_exp_s, --10 bits wide
                 q => exp_val_s
        );

    
    big_alu: entity work.fp_div_big_alu(Structural)
        generic map(WIDTH => WIDTH_FRACT+2+3,
                    WIDTH_FRACT => WIDTH_FRACT
        )
        port map(clk => clk,
                 rst => rst,
                 start => ba_start,
                 divisor => op2_fract_s,
                 preshift_flag_i => preshift_flag,
                 dividend => op1_fract_s,
                 result => ba_result_s,
                 ready => ba_rdy
        );

    --round_fract_res_s <= round_carry_s & "0" & round_fract_out_s & x"00000";

    --round_fract_res_s <= hidden_value_mux_x1 & round_fract_out_s & x"00000";


    mux_norm_fract: entity work.mux2on1(Behavioral)
        generic map(WIDTH => WIDTH_FRACT+WIDTH_GRS) --26 bits
        port map(x0 => ba_result_s,
                 x1 => round_fract_out_s,
                 sel => mres_sel,
                 y => norm_d_s
        );

    norm_shift_reg: entity work.shift_reg_d0(Behavioral)
        generic map(WIDTH => WIDTH_FRACT+WIDTH_GRS)
        port map(clk => clk,
                 rst => rst,
                 en => norm_en,
                 ctrl => norm_ctrl,
                 d0_fsm => norm_d0_fsm,
                 d => norm_d_s,
                 q => norm_q_s
        );
   


    mux_exp: entity work.mux2on1(Behavioral)
        generic map(WIDTH => WIDTH_EXP)
        port map(x0 => exp_val_s(WIDTH_EXP-1 downto 0), --prosledjujem nizih 8 bita
                 x1 => round_exp_out_s,
                 sel => mexp_sel, --signal from control path
                 y => exp_s
                );
        
        
    incr_decr_block: entity work.incr_decr(Behavioral)
        generic map(WIDTH => WIDTH_EXP)
        port map(clk => clk,
                 rst => rst,
                 en => incr_decr_en,
                 op1 => exp_s,
                 ctrl => incr_decr_ctrl,
                 result => round_exp_in_s
        );

    norm_exp <= round_exp_in_s;

    round_block: entity work.rounding_block(Behavioral)
        generic map(WIDTH_EXT_FRACT => WIDTH_FRACT + WIDTH_GRS,
                    WIDTH_EXP => WIDTH_EXP,
                    WIDTH_GRS => WIDTH_GRS
            )
        port map(en => round_en,
                 fract_in => norm_q_s,
                 exp_in => round_exp_in_s,
                 fract_out => round_fract_out_s,
                 exp_out => round_exp_out_s,
                 round_rdy => round_rdy,
                 nx_flag => nx_flag,
                 round_carry => round_carry_s
        );
    
    round_carry <= round_carry_s;
    final_result_s <= res_sign & round_exp_out_s & round_fract_out_s(WIDTH_FRACT+WIDTH_GRS-1 downto 3);    
        
    output_reg: entity work.d_reg(Behavioral)
        generic map(WIDTH => WIDTH)
        port map(clk => clk,
                 rst => rst,
                 en => output_reg_en,
                 d => final_result_s,
                 q => result
        );


end Structural;
