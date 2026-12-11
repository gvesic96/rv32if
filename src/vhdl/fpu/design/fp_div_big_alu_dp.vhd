----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/23/2026 12:11:16 PM
-- Design Name: 
-- Module Name: fp_div_big_alu_dp - Structural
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

entity fp_div_big_alu_dp is
    Generic (WIDTH : positive := 28;
             WIDTH_FRACT : positive := 23
            );
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           divisor : in STD_LOGIC_VECTOR(WIDTH_FRACT-1 downto 0);
           dividend : in STD_LOGIC_VECTOR(WIDTH_FRACT-1 downto 0);
           
           divisor_ctrl_i : in STD_LOGIC_VECTOR(1 downto 0);
           divisor_en_i : in STD_LOGIC;
           divisor_d0_fsm_i : in STD_LOGIC;
           
           quotient_ctrl_i : in STD_LOGIC_VECTOR(1 downto 0);
           quotient_en_i   : in STD_LOGIC;
           quotient_d0_fsm_i : in STD_LOGIC;
           
           alu_sel_i : in STD_LOGIC;
           alu_en_i : in STD_LOGIC;
           load_sel_i : in STD_LOGIC;
           rmn_we_i : in STD_LOGIC;
           --d_quotient_cp : in STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           
           rmn_sign_o : out STD_LOGIC;
           
           grs_gen_en_i : in STD_LOGIC;
           
           preshift_flag_i : in STD_LOGIC;
           
           quotient_o : out STD_LOGIC_VECTOR(WIDTH_FRACT+2 downto 0) --fract + grs width
           --remainder : out STD_LOGIC_VECTOR(WIDTH-1 downto 0)
           );
end fp_div_big_alu_dp;

architecture Structural of fp_div_big_alu_dp is
    
    signal q_divisor_s : STD_LOGIC_VECTOR(2*WIDTH-1 downto 0);
    signal divisor_s : STD_LOGIC_VECTOR(2*WIDTH-1 downto 0);
    signal q_quotient_s: STD_LOGIC_VECTOR(WIDTH-1 downto 0);
    signal q_remainder_s : STD_LOGIC_VECTOR(2*WIDTH-1 downto 0);
    signal d_remainder_s : STD_LOGIC_VECTOR(2*WIDTH-1 downto 0);
    signal alu_out_s : STD_LOGIC_VECTOR(2*WIDTH-1 downto 0);
    signal dividend_s : STD_LOGIC_VECTOR(2*WIDTH-1 downto 0);

    signal dividend_ext_s, divisor_ext_s : STD_LOGIC_VECTOR(WIDTH-1 downto 0);
    signal grs_s : STD_LOGIC_VECTOR(2 downto 0);

begin

    divisor_s <= divisor_ext_s & (WIDTH-1 downto 0 => '0'); -- trebalo bi da bude skalabilno
    --dividend_s <= (2*WIDTH-1 downto WIDTH => '0') & dividend;
    dividend_s <= dividend_ext_s & (WIDTH-1 downto 0 => '0');
    
    preshift_block: entity work.fp_div_ba_preshift(Behavioral)
        Generic map(WIDTH_FRACT => WIDTH_FRACT)
        Port map( preshift_flag_i => preshift_flag_i,
                  dividend_i => dividend,
                  divisor_i => divisor,
                  dividend_ext_o => dividend_ext_s,
                  divisor_ext_o => divisor_ext_s
        );
    
    
    divisor_reg: entity work.shift_reg_d0(Behavioral)
        Generic map(WIDTH => 2*WIDTH)
        Port map( clk => clk,
                  rst => rst,
                  ctrl => divisor_ctrl_i,
                  en => divisor_en_i,
                  d0_fsm => divisor_d0_fsm_i,
                  d => divisor_s,
                  q => q_divisor_s
        );
    
    quotient_reg: entity work.shift_reg_d0(Behavioral)
        Generic map(WIDTH => WIDTH)
        Port map( clk => clk,
                  rst => rst,
                  ctrl => quotient_ctrl_i,
                  en => quotient_en_i,
                  d0_fsm => quotient_d0_fsm_i,
                  d => (others=>'0'),
                  q => q_quotient_s
        );
    
    alu: entity work.fp_div_ba_alu(Behavioral)
        Generic map(WIDTH => 2*WIDTH)
        Port map( op1 => q_remainder_s,
                  op2 => q_divisor_s,
                  en => alu_en_i,
                  sel => alu_sel_i,
                  result => alu_out_s
        );
    
    
    mux: entity work.mux2on1(Behavioral)
        Generic map(WIDTH => 2*WIDTH)
        Port map( x0 => alu_out_s,
                  x1 => dividend_s,
                  sel => load_sel_i,
                  y => d_remainder_s
        ); 
    
    remainder_reg: entity work.d_reg(Behavioral)
        Generic map(WIDTH => 2*WIDTH)
        Port map( clk => clk,
                  rst => rst,
                  d => d_remainder_s,
                  q => q_remainder_s,
                  en => rmn_we_i
        );
        
    --rmn_val_o <= q_remainder_s;
    rmn_sign_o <= q_remainder_s(2*WIDTH-1);
        
    grs_gen: entity work.fp_div_ba_grs_gen(Behavioral)
        Generic map(WIDTH_FRACT => WIDTH_FRACT)
        Port map( quotient_i => q_quotient_s,
                  remainder_i => q_remainder_s,
                  grs_gen_en_i => grs_gen_en_i,
                  grs_o => grs_s
        );
    
            
        quotient_o <= q_quotient_s(WIDTH_FRACT+3 downto 4) & grs_s;
        --remainder <= q_remainder_s(WIDTH-1 downto 0);
        --rmn_val_cp <= q_remainder_s;



end Structural;
