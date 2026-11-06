----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/4/2026 13:12:16 PM
-- Design Name: 
-- Module Name: csr_unit - Behavioral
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

entity csr_unit is
    Port ( clk : in STD_LOGIC;
		   rst : in STD_LOGIC;
		   fflags_i : in STD_LOGIC_VECTOR(4 downto 0)
           );
end csr_unit;

architecture Behavioral of csr_unit is

	signal fcsr_s, fcsr_next : STD_LOGIC_VECTOR(4 downto 0);

begin

    fcsr_next(0) <= fcsr_s(0) or fflags_i(0);
	fcsr_next(1) <= fcsr_s(1) or fflags_i(1);
	fcsr_next(2) <= fcsr_s(2) or fflags_i(2);
	fcsr_next(3) <= fcsr_s(3) or fflags_i(3);
	fcsr_next(4) <= fcsr_s(4) or fflags_i(4);
	
	fp_csr: process(clk, rst) is
    begin
      if(rst = '0') then
	    fcsr_s <= (others => '0');
      elsif (rising_edge(clk)) then
	    fcsr_s <= fcsr_next;
	  end if;
    end process;



end Behavioral;
