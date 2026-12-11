----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/23/2026 08:05:38 PM
-- Design Name: 
-- Module Name: fp_div_ba_alu - Behavioral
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

entity fp_div_ba_alu is
    Generic(WIDTH : positive := 64);
    Port (
        op1 : in STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        op2 : in STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        sel : in std_logic;
        en : in std_logic;
        
        result : out STD_LOGIC_VECTOR(WIDTH-1 downto 0)
    );
end fp_div_ba_alu;

architecture Behavioral of fp_div_ba_alu is

    signal result_s : unsigned(WIDTH downto 0);

begin

    alu: process (en, sel, op1, op2) is
    begin
      if(en = '1') then
        if(sel ='0') then
            --addition
            result_s <= unsigned('0' & op1) + unsigned('0' & op2);
          else
            --subtraction   2's complement
            result_s <= unsigned('0' & op1) + (not(unsigned('0' & op2))+1);
        end if;
        else
          result_s <= (others=>'0');
          
      end if;
      
    end process alu;

    result <= std_logic_vector(result_s(WIDTH-1 downto 0));
    
end Behavioral;
