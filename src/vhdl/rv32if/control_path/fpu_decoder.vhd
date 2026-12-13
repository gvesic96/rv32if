----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/25/2026 12:14:16 PM
-- Design Name: 
-- Module Name: fpu_decoder - Behavioral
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

entity fpu_decoder is
    Port ( opcode_i : in STD_LOGIC_VECTOR (6 downto 0);
           funct5_i : in STD_LOGIC_VECTOR (4 downto 0);
           rm_i : in STD_LOGIC_VECTOR (2 downto 0);
           fmt_i : in STD_LOGIC_VECTOR (1 downto 0);
           fpu_op_sel_o : out STD_LOGIC_VECTOR (1 downto 0));
end fpu_decoder;

architecture Behavioral of fpu_decoder is

begin

    fp_ctrl_dec: process(opcode_i, funct5_i, rm_i, fmt_i) is
    begin
      --defualut values
      fpu_op_sel_o <= "00";
      
      case opcode_i is
        when "1010011" =>
          if(funct5_i="00000") then
            fpu_op_sel_o <= "00"; --addition
          elsif(funct5_i="00001") then
            fpu_op_sel_o <= "01"; --subtraction
          elsif(funct5_i="00010") then
            fpu_op_sel_o <= "10"; --multiplication
          elsif(funct5_i="00011") then
            fpu_op_sel_o <= "11"; --division
          end if;
        
        when others =>
          fpu_op_sel_o <= "00";
      end case;
    end process;




end Behavioral;
