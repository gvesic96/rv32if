----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/24/2026 01:19:26 PM
-- Design Name: 
-- Module Name: fpu_controller - Behavioral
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

entity fpu_controller is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           fpu_rdy_i : in STD_LOGIC;
           opcode_i : in STD_LOGIC_VECTOR (6 downto 0);
           fpu_start_o : out STD_LOGIC;
           fp_rd_we_o : out STD_LOGIC;
           fp_mem_to_reg_o : out STD_LOGIC;
           pc_en_o : out STD_LOGIC);
end fpu_controller;

architecture Behavioral of fpu_controller is
    --types of state machine
    --type  fpu_state_type is (IDLE, BUSY, READY);
    --signal state_reg, state_next : fpu_state_type;

    signal busy_s, busy_next : STD_LOGIC;
begin
    --treba napraviti fsm koji ima dva 3 stanja - IDLE, BUSY, READY
    
    --state_proc: process (clk, rst)
    
    process (clk, rst) is
    begin
      if(rst='1') then
        busy_s <= '0';
      else
        if(rising_edge(clk)) then
          busy_s <= busy_next;
        end if;
      end if;
    end process;
    
    process(opcode_i, fpu_rdy_i, busy_s) is
    begin
      fpu_start_o <= '0';
      fp_rd_we_o <= '0';
      pc_en_o <= '1';
      busy_next <= busy_s;
      fp_mem_to_reg_o <= '0';
      
      if(busy_s='0') then
        case opcode_i is
          when "1010011" =>     --FADD, FSUB, FMUL, FDIV
            fpu_start_o <= '1';
            busy_next <= '1';
            pc_en_o <= '0';
          when "0000111" =>     --FLW instruckija (LOAD)
            fp_mem_to_reg_o <= '1';
            fp_rd_we_o <= '1';
          when others =>
            
        end case;
      else
        pc_en_o <= '0';
        if(fpu_rdy_i='1') then
          busy_next <= '0';
          fp_rd_we_o <= '1';
          pc_en_o <= '1';
        end if;
      end if;
    end process;


end Behavioral;
