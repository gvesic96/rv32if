----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/25/2026 06:14:05 PM
-- Design Name: 
-- Module Name: fp_div_ba_grs_gen - Behavioral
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
use ieee.numeric_std.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity fp_div_ba_grs_gen is
    Generic ( WIDTH_FRACT : positive := 23);
    Port ( quotient_i : in STD_LOGIC_VECTOR (WIDTH_FRACT+5-1 downto 0);
           remainder_i : in STD_LOGIC_VECTOR (2*(WIDTH_FRACT+5)-1 downto 0);
           grs_gen_en_i : in STD_LOGIC;
           grs_o : out STD_LOGIC_VECTOR (2 downto 0));
end fp_div_ba_grs_gen;

architecture Behavioral of fp_div_ba_grs_gen is

begin

    process(quotient_i, remainder_i, grs_gen_en_i) is
    begin
      if(grs_gen_en_i = '1') then
        if(unsigned(remainder_i)>0 or quotient_i(0)='1') then
          grs_o <= quotient_i(3 downto 2) & '1';
        else
          grs_o <= quotient_i(3 downto 1);
        end if;
      else
        grs_o <= (others=>'0');
      end if;
    
    end process;

end Behavioral;
