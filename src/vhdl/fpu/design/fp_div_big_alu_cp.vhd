----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/23/2026 12:11:16 PM
-- Design Name: 
-- Module Name: fp_div_big_alu_cp - Behavioral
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

entity fp_div_big_alu_cp is
    Generic( WIDTH : positive := 28);
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           start : in STD_LOGIC;
           
           rmn_sign_i : in STD_LOGIC;
           
           rmn_we : out STD_LOGIC;
           
           load_sel : out STD_LOGIC;
           alu_en : out STD_LOGIC;
           alu_sel : out STD_LOGIC;
           
           quotient_ctrl : out STD_LOGIC_VECTOR (1 downto 0);
           quotient_d0_fsm : out STD_LOGIC;
           quotient_en : out STD_LOGIC;
           
           divisor_ctrl : out STD_LOGIC_VECTOR (1 downto 0);
           divisor_d0_fsm : out STD_LOGIC;
           divisor_en : out STD_LOGIC;
           
           grs_gen_en : out STD_LOGIC;
           
           ready : out STD_LOGIC);
end fp_div_big_alu_cp;

architecture Behavioral of fp_div_big_alu_cp is

    type div_state_type is (IDLE, SUBTRACT, CHECK_RESULT, READY_STATE);
    signal state_reg, state_next : div_state_type;

    signal cnt_s, cnt_next : unsigned (6 downto 0) := (others => '0');

    --constant count_c : natural := WIDTH;

begin

    state_proc: process (rst, clk) is
    begin
      if (rst = '1') then
        state_reg <=  IDLE;
        cnt_s <= (others=>'0');
      elsif (clk'event and clk = '1') then
        state_reg <= state_next;
        cnt_s <= cnt_next;
      end if;
    end process state_proc;

    control_proc: process (state_reg, start, cnt_s, rmn_sign_i) is
    begin
      
      --NEED TO ASSIGN DEFAULT VALUES TO OUTPUT SIGNALS
      --d_quotient <= (others => '0');
      rmn_we <= '0';
      load_sel <= '0';
      alu_en <= '0';
      alu_sel <= '0';
      
      quotient_ctrl <= "00";
      quotient_d0_fsm <= '0';
      quotient_en <= '1';
      
      divisor_ctrl <= "00";
      divisor_d0_fsm <= '0';
      divisor_en <= '1';
      
      grs_gen_en <= '0';
      
      ready <= '0';
      
      cnt_next <= cnt_s;
      
      
      case state_reg is
        when IDLE =>
          if(start = '0') then
            state_next <= IDLE;
            --rmn_we <= '1';
          else
            divisor_ctrl <= "11";
            load_sel <= '1';
            rmn_we <= '1';
            state_next <= SUBTRACT;
          end if;
        when SUBTRACT =>  --SUBTRACT
          rmn_we <= '1';
          alu_en <=  '1';
          alu_sel <= '1';
          state_next <= CHECK_RESULT;
        when CHECK_RESULT =>  --CHECK RESULT
          --rmn_we <= '0';
          --alu_en <= '0';
          if(rmn_sign_i = '0') then --TESTING ONLY MSB BIT FOR <0 or >0
            --REMAINDER IS POSITIVE
            alu_en <= '0';
            rmn_we <= '0';
            quotient_d0_fsm <= '1'; --shift '1' from left into quotient register
            quotient_ctrl <= "01";
            divisor_ctrl <= "10";
            cnt_next <= cnt_s +1;
            if(cnt_s < 27) then
              --STARTED COUNTIG FROM 0 -> 64 is the 65th iteration !
              state_next <= SUBTRACT;
            else
              state_next <= READY_STATE;
              --ready <= '1';
            end if;
          else
            --REMAINDER IS NEGATIVE
            rmn_we <= '1';
            alu_en <= '1';
            alu_sel <= '0'; --set to zero for ADDITION
            quotient_d0_fsm <= '0'; --shift '0' from left into quotient register
            quotient_ctrl <= "01";
            divisor_ctrl <= "10";
            cnt_next <= cnt_s + 1;
            if(cnt_s < 27) then
              --STARTED COUNTIG FROM 0 -> 64 is the 65th iteration !
              state_next <= SUBTRACT;
            else
              state_next <= READY_STATE;
              --ready <= '1';
            end if;
          end if;
        
        when READY_STATE =>
          grs_gen_en <= '1';
          cnt_next <= (others => '0');
          ready <= '1';
          quotient_en <= '0'; --clear quotient register to zeros
          divisor_en <= '0';  --clear divisor register to zeros
          rmn_we <= '1';      --write all zeros from alu into remainder register
          state_next <= IDLE;
          
        when others =>
          state_next <= IDLE;
          
      end case;
    end process control_proc;


end Behavioral;
