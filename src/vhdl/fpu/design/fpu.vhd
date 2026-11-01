----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08/21/2026 10:19:34 AM
-- Design Name: 
-- Module Name: fpu - Structural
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

entity fpu is
    Generic (WIDTH : positive := 32;
             WIDTH_EXP : positive := 8;
             WIDTH_FRACT : positive := 23;
             WIDTH_GRS : positive := 3
             );
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           start : in STD_LOGIC;
           op_sel : in STD_LOGIC_VECTOR (1 downto 0);
           op1 : in STD_LOGIC_VECTOR (31 downto 0);
           op2 : in STD_LOGIC_VECTOR (31 downto 0);
           
           fflags : out STD_LOGIC_VECTOR(4 downto 0);
           rdy : out STD_LOGIC;
           result : out STD_LOGIC_VECTOR (31 downto 0));
end fpu;

architecture Structural of fpu is

    signal start_add_s, start_mul_s, start_div_s : STD_LOGIC;
    signal result_s : STD_LOGIC_VECTOR(WIDTH-1 downto 0);
    signal op2_sign_s : STD_LOGIC;
    signal op2_s : STD_LOGIC_VECTOR (WIDTH-1 downto 0);
    signal result_add_s, result_mul_s, result_div_s : STD_LOGIC_VECTOR(WIDTH-1 downto 0);
    signal rdy_add_s, rdy_mul_s, rdy_div_s : STD_LOGIC;
    signal fflags_add_s, fflags_mul_s : STD_LOGIC_VECTOR(4 downto 0);
begin

    
    --modifiled second operand for addition and subtraction
    op2_s <= op2_sign_s & op2(WIDTH-2 downto 0);
    rdy <= rdy_add_s or rdy_mul_s;
    --fflags <= fflags_add_s;
    
    fflags(4) <= fflags_add_s(4) or fflags_mul_s(4);
    fflags(3) <= fflags_add_s(3) or fflags_mul_s(3);
    fflags(2) <= fflags_add_s(2) or fflags_mul_s(2);
    fflags(1) <= fflags_add_s(1) or fflags_mul_s(1);
    fflags(0) <= fflags_add_s(0) or fflags_mul_s(0);


    --start_proc: process (start, op_sel) is
    --begin
    --  if(start='1') then
    --    if(op_sel="00") then
    --      --addition
    --      start_add_s <= '1';
    --      op2_sign_s <= op2(WIDTH-1);
    --    elsif(op_sel="01") then
    --      --subtraciton
    --      start_add_s <= '1';
    --      op2_sign_s <= not (op2(WIDTH-1));
    --    elsif(op_sel="10") then
    --      --multiplication
    --      start_mul_s <= '1';
    --      op2_sign_s <= op2(WIDTH-1);
    --    else
    --      --division
    --      start_div_s <= '1';
    --      op2_sign_s <= op2(WIDTH-1);
    --    end if;
    --  else
    --    start_add_s <= '0';
    --    start_mul_s <= '0';
    --    start_div_s <= '0';
    --    op2_sign_s <= op2(WIDTH-1);
    --  end if;
    --end process start_proc;

    operation_decoder: entity work.operation_dec(Behavioral)
        port map(start => start,
                 op_sel => op_sel,
                 op2_sign_in => op2(WIDTH-1),
                 op2_sign_out => op2_sign_s,
                 start_add => start_add_s,
                 start_mul => start_mul_s,
                 start_div => start_div_s
        );


    fp_add: entity work.add_module(Structural)
        generic map(WIDTH => WIDTH,
                    WIDTH_EXP => WIDTH_EXP,
                    WIDTH_FRACT => WIDTH_FRACT,
                    WIDTH_GRS => WIDTH_GRS
        )
        port map(clk => clk,
                 rst => rst,
                 start => start_add_s,
                 op1 => op1,
                 op2 => op2_s,
                 result => result_add_s,
                 rdy => rdy_add_s,
                 fflags => fflags_add_s
        );

    fp_mul: entity work.fp_mul(Structural)
        generic map(WIDTH => WIDTH,
                    WIDTH_EXP => WIDTH_EXP,
                    WIDTH_FRACT => WIDTH_FRACT,
                    WIDTH_GRS => WIDTH_GRS
        )
        port map(clk => clk,
                 rst => rst,
                 start => start_mul_s,
                 op1 => op1,
                 op2 => op2,
                 result => result_mul_s,
                 rdy => rdy_mul_s,
                 fflags => fflags_mul_s
        );

    with op_sel select
        result <= result_add_s when "00",
                  result_add_s when "01",
                  result_mul_s when "10",
                  result_div_s when others;


end Structural;
