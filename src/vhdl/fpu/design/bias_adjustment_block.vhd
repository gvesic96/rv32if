----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/15/2026 01:36:03 PM
-- Design Name: 
-- Module Name: bias_adjustment_block - Behavioral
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

entity bias_adjustment_block is
    Generic (WIDTH_EXP : positive := 8
    );
    Port ( exp_i : in STD_LOGIC_VECTOR (WIDTH_EXP downto 0); --input is 9 bits (signed value)
           exp_o : out STD_LOGIC_VECTOR (WIDTH_EXP+1 downto 0); --output is 10 bits (signed value)
           sel_i : in STD_LOGIC);
end bias_adjustment_block;

architecture Behavioral of bias_adjustment_block is

    signal exp_s : unsigned(WIDTH_EXP+1 downto 0);
    
begin

    bias_adj_proc: process(exp_i, sel_i) is
      begin
        if(sel_i='0') then
          --sign extended value to 10 bits
          exp_s <= unsigned(exp_i(WIDTH_EXP) & exp_i)+127; --adding bias
        else
          --sign extended value to 10 bits
          --exp_s <= unsigned(exp_i(WIDTH_EXP) & exp_i)-127; --subtracting bias
          exp_s <= unsigned('0' & exp_i)-127; --subtracting bias
        end if;
      end process;

      exp_o <= std_logic_vector(exp_s);



end Behavioral;
