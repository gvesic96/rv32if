----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/24/2026 07:22:02 PM
-- Design Name: 
-- Module Name: fp_div_ba_preshift - Behavioral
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

entity fp_div_ba_preshift is
    Generic(WIDTH_FRACT : positive := 23);
    Port ( preshift_flag_i : in STD_LOGIC;
           dividend_i : in STD_LOGIC_VECTOR (WIDTH_FRACT-1 downto 0);
           divisor_i : in STD_LOGIC_VECTOR (WIDTH_FRACT-1 downto 0);
           dividend_ext_o : out STD_LOGIC_VECTOR (WIDTH_FRACT+2+3-1 downto 0); --hidden 2, grs 3, (27 downto 0)
           divisor_ext_o : out STD_LOGIC_VECTOR (WIDTH_FRACT+2+3-1 downto 0)); --hidden 2, grs 3, (27 downto 0)
end fp_div_ba_preshift;

architecture Behavioral of fp_div_ba_preshift is

    signal dividend_s, divisor_s : std_logic_vector(WIDTH_FRACT+2+3-1 downto 0);

begin

  preshift_proc: process(preshift_flag_i, dividend_i, divisor_i) is
    begin
      
      divisor_s <= "01" & divisor_i & "000";
      if(preshift_flag_i='1') then
        dividend_s <= "1" & dividend_i & "0000";
      else
        dividend_s <= "01" & dividend_i & "000";
      end if;
    
    end process;

    dividend_ext_o <= dividend_s;
    divisor_ext_o <= divisor_s;


end Behavioral;
