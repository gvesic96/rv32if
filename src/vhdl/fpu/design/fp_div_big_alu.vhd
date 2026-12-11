----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/23/2026 12:11:16 PM
-- Design Name: 
-- Module Name: fp_div_big_alu - Structural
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

entity fp_div_big_alu is
    Generic (WIDTH : positive := 28;
             WIDTH_FRACT : positive := 23
    );
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           start : in STD_LOGIC;
           divisor : in STD_LOGIC_VECTOR(WIDTH_FRACT-1 downto 0);
           dividend : in STD_LOGIC_VECTOR(WIDTH_FRACT-1 downto 0);
           
           preshift_flag_i : in STD_LOGIC;
           --quotient : out STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           --remainder : out STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           result : out STD_LOGIC_VECTOR(WIDTH_FRACT+3-1 downto 0);
           ready : out STD_LOGIC);
end fp_div_big_alu;

architecture Structural of fp_div_big_alu is

    signal d_quotient_s : STD_LOGIC_VECTOR(WIDTH-1 downto 0);
    signal rmn_we_s : STD_LOGIC;
    signal load_sel_s : STD_LOGIC;
    signal alu_en_s : STD_LOGIC;
    signal alu_sel_s : STD_LOGIC;
    
    signal divisor_ctrl_s : STD_LOGIC_VECTOR(1 downto 0);
    signal divisor_en_s, divisor_d0_fsm_s : STD_LOGIC;
    
    signal quotient_ctrl_s : STD_LOGIC_VECTOR(1 downto 0);
    signal quotient_en_s, quotient_d0_fsm_s : STD_LOGIC;
    
    signal grs_gen_en_s : STD_LOGIC;
    
    signal rmn_sign_s : STD_LOGIC;
    
    
    

begin

    --top modul za instanciranje control_path i data_path modula
    control_path: entity work.fp_div_big_alu_cp(Behavioral)
        Generic map(WIDTH => WIDTH)
        Port map( clk => clk,
                  rst => rst,
                  start => start,
                  
                  
                  rmn_we => rmn_we_s,
                  load_sel => load_sel_s,
                  alu_en => alu_en_s,
                  alu_sel => alu_sel_s,
                  rmn_sign_i => rmn_sign_s,
                  
                  divisor_ctrl => divisor_ctrl_s,
                  divisor_d0_fsm => divisor_d0_fsm_s,
                  divisor_en => divisor_en_s,
                  
                  quotient_ctrl => quotient_ctrl_s,
                  quotient_d0_fsm => quotient_d0_fsm_s,
                  quotient_en => quotient_en_s,
                  
                  grs_gen_en => grs_gen_en_s,
                  
                  ready => ready
        );

    data_path: entity work.fp_div_big_alu_dp(Structural)
        Generic map(WIDTH => WIDTH,
                    WIDTH_FRACT => WIDTH_FRACT
        )
        Port map( clk => clk,
                  rst => rst,
                  divisor => divisor,
                  dividend => dividend,
                  preshift_flag_i => preshift_flag_i,
                  
                  rmn_we_i => rmn_we_s,
                  load_sel_i => load_sel_s,
                  alu_en_i => alu_en_s,
                  alu_sel_i => alu_sel_s,
                  rmn_sign_o => rmn_sign_s,
                  divisor_ctrl_i => divisor_ctrl_s,
                  divisor_d0_fsm_i => divisor_d0_fsm_s,
                  divisor_en_i => divisor_en_s,
                  
                  quotient_ctrl_i => quotient_ctrl_s,
                  quotient_d0_fsm_i => quotient_d0_fsm_s,
                  quotient_en_i => quotient_en_s,
                  
                  grs_gen_en_i => grs_gen_en_s,
                  
                  quotient_o => result
                  --remainder => remainder
        );


end Structural;
