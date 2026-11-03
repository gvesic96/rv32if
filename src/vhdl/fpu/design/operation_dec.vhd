----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09/02/2026 12:08:23 AM
-- Design Name: 
-- Module Name: operation_dec - Behavioral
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

entity operation_dec is
    Port ( start : in STD_LOGIC;
           op_sel : in STD_LOGIC_VECTOR (1 downto 0);
           
           op2_sign_in : in STD_LOGIC;
           op2_sign_out : out STD_LOGIC;
           
           start_add : out STD_LOGIC;
           start_mul : out STD_LOGIC;
           start_div : out STD_LOGIC
           
           );
end operation_dec;

architecture Behavioral of operation_dec is

    signal start_add_s, start_mul_s, start_div_s : STD_LOGIC;
    signal op2_sign_s : STD_LOGIC;

begin

    start_add <= start_add_s;
    start_mul <= start_mul_s;
    start_div <= start_div_s;
    op2_sign_out <= op2_sign_s;

    start_proc: process (start, op_sel, op2_sign_in) is
    begin
      start_add_s <= '0';
      start_mul_s <= '0';
      start_div_s <= '0';
      if(start='1') then
        if(op_sel="00") then
          --addition
          start_add_s <= '1';
          op2_sign_s <= op2_sign_in;
        elsif(op_sel="01") then
          --subtraciton
          start_add_s <= '1';
          op2_sign_s <= not (op2_sign_in);
        elsif(op_sel="10") then
          --multiplication
          start_mul_s <= '1';
          op2_sign_s <= op2_sign_in;
        else
          --division
          start_div_s <= '1';
          op2_sign_s <= op2_sign_in;
        end if;
      else
        start_add_s <= '0';
        start_mul_s <= '0';
        start_div_s <= '0';
        op2_sign_s <= op2_sign_in;
      end if;
    end process start_proc;





end Behavioral;
