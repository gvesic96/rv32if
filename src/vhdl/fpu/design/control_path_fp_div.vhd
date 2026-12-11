----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/07/2026 11:02:35 PM
-- Design Name: 
-- Module Name: control_path_fp_div - Behavioral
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
use IEEE.numeric_std.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity control_path_fp_div is
    Generic (WIDTH : positive := 32;
             WIDTH_EXP : positive := 8;
             WIDTH_FRACT : positive := 23
            );
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           start : in STD_LOGIC;

           op1 : in STD_LOGIC_VECTOR(WIDTH-1 downto 0);
           op2 : in STD_LOGIC_VECTOR(WIDTH-1 downto 0);

           
           operands_en : out STD_LOGIC;
           sa_sel : out STD_LOGIC;
           exp_val : in STD_LOGIC_VECTOR(WIDTH_EXP+2-1 downto 0); --10bits wide
           exp_reg_en : out STD_LOGIC;
           bias_adj_sel : out STD_LOGIC;
           
           preshift_flag : out STD_LOGIC;
           --ba_en : out STD_LOGIC;
           ba_start : out STD_LOGIC;
           ba_rdy : in STD_LOGIC;
           
           mres_sel : out STD_LOGIC;
           
           norm_en : out STD_LOGIC;
           norm_ctrl : out STD_LOGIC_VECTOR(1 downto 0);
           norm_d0_fsm : out STD_LOGIC;
           
           
           mexp_sel : out STD_LOGIC;
           incr_decr_en : out STD_LOGIC;
           incr_decr_ctrl : out STD_LOGIC_VECTOR(1 downto 0);
           norm_exp : in STD_LOGIC_VECTOR(WIDTH_EXP-1 downto 0);
           
           
           round_en : out STD_LOGIC;
           round_rdy : in STD_LOGIC;
           round_carry : in STD_LOGIC;
           nx_flag_in : in STD_LOGIC;
           
           output_reg_en : out STD_LOGIC;
           
           res_sign : out STD_LOGIC;
           
           fflags : out STD_LOGIC_VECTOR(4 downto 0);
           rdy : out STD_LOGIC
           );
end control_path_fp_div;

architecture Behavioral of control_path_fp_div is

    type div_state_type is (IDLE, INPUT_CHECK, DIV, NORM, ROUND, READY);
    signal state_next, state_reg : div_state_type;

    signal op1_exp_s, op2_exp_s : STD_LOGIC_VECTOR(WIDTH_EXP-1 downto 0) := (others=>'0');
    signal op1_fract_s, op2_fract_s : STD_LOGIC_VECTOR(WIDTH_FRACT-1 downto 0) := (others=>'0');
    signal op1_sign_s, op2_sign_s : STD_LOGIC;
    signal res_sign_s, res_sign_next : STD_LOGIC := '0';
    
    signal input_comb_s, input_comb_next : STD_LOGIC_VECTOR(1 downto 0);
    signal ba_work_flag_s, ba_work_flag_next : STD_LOGIC;
    signal hidden_value_s, hidden_value_next : STD_LOGIC_VECTOR(1 downto 0);
    signal preshift_flag_s, preshift_flag_next : STD_LOGIC;
    
    signal nv_flag_s, nv_flag_next : STD_LOGIC; --fflags(4)
    signal dz_flag_s, dz_flag_next : STD_LOGIC; --fflags(3)
    signal of_flag_s, of_flag_next : STD_LOGIC; --fflags(2)
    signal uf_flag_s, uf_flag_next : STD_LOGIC; --fflags(1)
    signal nx_flag_s, nx_flag_next : STD_LOGIC; --fflags(0)

begin

    op1_sign_s <= op1(WIDTH-1);
    op1_exp_s <=  op1(WIDTH-2 downto WIDTH_FRACT);
    op1_fract_s <= op1(WIDTH_FRACT-1 downto 0);
    
    op2_sign_s <= op2(WIDTH-1);
    op2_exp_s <=  op2(WIDTH-2 downto WIDTH_FRACT);
    op2_fract_s <= op2(WIDTH_FRACT-1 downto 0);
    
    preshift_flag <= preshift_flag_s;
    res_sign <= res_sign_s;
    
    fflags <= nv_flag_s & dz_flag_s & of_flag_s & uf_flag_s & nx_flag_s;
    
    state_proc: process(clk, rst) is
    begin
        if(rst='1') then
          state_reg <= IDLE;
          preshift_flag_s <= '0';
          hidden_value_s <= "00";
          ba_work_flag_s <= '0';
          res_sign_s <= '0';
          input_comb_s <= "00";
          nv_flag_s <= '0';
          dz_flag_s <= '0';
          of_flag_s <= '0';
          uf_flag_s <= '0';
          nx_flag_s <= '0';
        else
          if(rising_edge(clk)) then
            state_reg <= state_next;
            preshift_flag_s <= preshift_flag_next;
            hidden_value_s <= hidden_value_next;
            ba_work_flag_s <= ba_work_flag_next;
            res_sign_s <= res_sign_next;
            input_comb_s <= input_comb_next;
            nv_flag_s <= nv_flag_next;
            dz_flag_s <= dz_flag_next;
            of_flag_s <= of_flag_next;
            uf_flag_s <= uf_flag_next;
            nx_flag_s <= nx_flag_next;
          end if;
        
        end if;
    end process;
    
    
    control_proc: process(start, state_reg, op1_sign_s, op1_fract_s, op1_exp_s, op2_sign_s, op2_fract_s, preshift_flag_s,
                          op2_exp_s, input_comb_s, exp_val, ba_work_flag_s, hidden_value_s, round_rdy, round_carry, ba_rdy, nx_flag_in) is
    begin
        --default signal value
        
        state_next <= state_reg;
        operands_en <= '0';
        sa_sel <= '0';
        exp_reg_en <= '0';
        hidden_value_next <= hidden_value_s;
        bias_adj_sel <= '0';
        preshift_flag_next <= preshift_flag_s;
        ba_work_flag_next <= ba_work_flag_s;
        res_sign_next <= res_sign_s;
        ba_start <= '0';
        mres_sel <= '0';
        mexp_sel <= '0';
        
        norm_en <= '1';
        norm_ctrl <= "00";
        norm_d0_fsm <= '0';
        
        incr_decr_en <= '1';
        incr_decr_ctrl <= "00";
        
        round_en <= '0';
        rdy <= '0';
        output_reg_en <= '0';
        
        input_comb_next <= input_comb_s;
        
        nv_flag_next <= nv_flag_s;
        dz_flag_next <= dz_flag_s;
        of_flag_next <= of_flag_s;
        uf_flag_next <= uf_flag_s;
        nx_flag_next <= nx_flag_s;
        
        
        case state_reg is
          --************************************** IDLE **********************************************
          when IDLE =>
            hidden_value_next <= "01";
            norm_en <= '0'; --proveriti ovaj signal, trebalo bi da ocisti norm_registar
            preshift_flag_next <= '0';
            nv_flag_next <= '0';
            dz_flag_next <= '0';
            of_flag_next <= '0';
            uf_flag_next <= '0';
            nx_flag_next <= '0';
            ba_work_flag_next <= '0';
            input_comb_next <= "11";
            res_sign_next <= '0';
            if(start='1') then
              state_next <= INPUT_CHECK;
              operands_en <= '1';
            else
              state_next <= IDLE;
            end if;
          
          --************************************** INPUT_CHECK ***************************************
          when INPUT_CHECK =>
            --ispitati ulaze i odrediti znak i input_comb promenljivu koja odlucuje kakav ce biti rezultat
            sa_sel <= '1'; --oduzimanje drugog eksponenta od prvog
            exp_reg_en <= '1'; --sacuvati vrednost eksponenta
            
            --sign determination
            if(op1_sign_s = op2_sign_s) then
              res_sign_next <= '0';
            else
              res_sign_next <= '1';
            end if;
        
            --prelazi u stanje nnorm podrazumevano ukoliko nema racunanja, rezultat = zero, inf, qNaN
            state_next <= NORM;
        
            if(unsigned(op1_exp_s)=0) then
              --op1 = 0
              if(unsigned(op2_exp_s)=255 and unsigned(op2_fract_s)>0) then
                --op2=NaN
                input_comb_next <= "01";
                --state_next<=RESULT_QNAN --deljenje nule sa NaN vrednoscu
                if(op2_fract_s(WIDTH_FRACT-1)='0') then
                  nv_flag_next <= '1'; -- u slucaju da je op2=sNaN
                else
                  nv_flag_next <= '0'; -- u slucaju da je op2=qNaN
                end if;
              elsif(unsigned(op2_exp_s)=0) then
                --op2=0
                input_comb_next <= "01";
                nv_flag_next <= '1';
                --state_next<=RESULT_QNAN; --deljenje nule nulom
              else
                --op2=norm number or inf
                input_comb_next <= "00"; --deljenje nule bilo kojom drugom vrednoscu osim nule i NaNa
                --state_next<=RESULT_ZERO;
              end if;
            
            else
              --op1 = NaN  or  op2 = NaN 
              if((unsigned(op1_exp_s)=255 and unsigned(op1_fract_s)>0) or (unsigned(op2_exp_s)=255 and unsigned(op2_fract_s)>0)) then
                input_comb_next <= "01";
                res_sign_next <= '0';
                --state_next<=RESULT_QNAN;
                if(((unsigned(op1_exp_s)=255 and unsigned(op1_fract_s)>0) and op1_fract_s(WIDTH_FRACT-1)='0') or 
                        ((unsigned(op2_exp_s)=255 and unsigned(op2_fract_s)>0) and op2_fract_s(WIDTH_FRACT-1)='0')) then
                  --sNaN detection
                  nv_flag_next <= '1';
                else
                  nv_flag_next <= '0';
                end if;
              --op1 = inf
              elsif(unsigned(op1_exp_s)=255 and unsigned(op1_fract_s)=0) then
                if(unsigned(op2_exp_s)=255 and unsigned(op2_fract_s)=0) then
                  --inf/inf --rezultat je qNaN uz not valid operation flag
                  input_comb_next <= "01";
                  res_sign_next <= '0';
                  nv_flag_next <= '1';
                  --state_next<=RESULT_QNAN;
                else
                  --inf/norm_number, inf/0
                  input_comb_next <= "10"; --za ovu ulaznu kombinaciju rezultat ce biti inf, nema dz zastavice
                  --state_next <= RESULT_INF;
                end if;
              --op1=norm_number
              elsif(unsigned(op1_exp_s)>0) then  
                if(unsigned(op2_exp_s)=0) then
                  --norm_number/0
                  input_comb_next <= "10";
                  --state_next <= RESULT_INF;
                  dz_flag_next <= '1';
                elsif(unsigned(op2_exp_s)=255 and unsigned(op2_fract_s)=0) then
                  --norm_number/inf
                  input_comb_next <= "00";
                  --state_next<=RESULT_ZERO;
                else
                  --norm_number/norm_number
                  input_comb_next <= "11";
                  state_next <= DIV;
                  if(unsigned(op1_fract_s)<unsigned(op2_fract_s)) then
                    preshift_flag_next <= '1';
                  end if;
                end if;
              end if;
            end if;
          
          --*************************************** DIV ******************************************
          when DIV =>
            
            if(ba_work_flag_s='0') then
              incr_decr_ctrl <= "11"; --load value into exponent increment decrement block
              if(exp_val(WIDTH_EXP+1)='1') then
                --exp with added bias <0, prva dva bita prosirenog eksponenta su "11" ili "10"
                --RESULT IS UNDERFLOW SO IT IS RESULT ZERO
                input_comb_next <= "00"; --RESULT_ZERO
                state_next <= NORM;
                uf_flag_next <= '1';
                nx_flag_next <= '1';
              elsif(exp_val(WIDTH_EXP+1 downto WIDTH_EXP) = "01") then
                --exp with added bias >255, prva dva bita prosirenog eksponenta su "01"
                --RESULT IS OVERFLOW              
                input_comb_next <= "10"; --RESULT_INF
                state_next <= NORM;
                of_flag_next <= '1';
                nx_flag_next <= '1';
              --prva dva bita prosirenog eksponenta su "00"
              elsif(unsigned(exp_val)=255) then
                if(preshift_flag_s='1') then
                  --preshift and reducing exponent
                  --rezultujuci eksponent ce biti 254
                  ba_start <= '1';
                  ba_work_flag_next <= '1';
                  state_next <= DIV;
                else
                  --exp=255, fract_1>=fract_2 
                  --RESULT IS OVERFLOW              
                  input_comb_next <= "10"; --RESULT_INF
                  state_next <= NORM;
                  of_flag_next <= '1';
                  nx_flag_next <= '1';
                end if;
              elsif(unsigned(exp_val)=0) then
                if(preshift_flag_s='1') then
                  --RESULT IS UNDERFLOW SO IT IS RESULT ZERO
                  --rezultujuci eksponent <0
                  
                  input_comb_next <= "00"; --RESULT_ZERO
                  state_next <= NORM;
                  uf_flag_next <= '1';
                  nx_flag_next <= '1';
                else
                  --rezultujuci eksponent 0 -> pocinje deljenje
                  --dozovljen je rad sa eksponentom nula jer se kasnije moze nakon zaokruzivanja inkrementirati eksponent i postati 1
                  ba_start <= '1';
                  ba_work_flag_next <= '1';
                  --incr_decr_ctrl <= "11"; --load value into incr_decr_block
                  state_next <= DIV;
                end if;
              else
              -- 0 < exp_value < 255
                
                ba_start <= '1';
                ba_work_flag_next <= '1';
                state_next <= DIV;
              end if;
            else
            --BIG_ALU WORKING      
              --ba_work_flag_s = 1
              if(ba_rdy='0') then
                state_next <= DIV;
              else
                --CALCULATION HAS FINISHED
                ba_work_flag_next <= '0';
                --PRELAZAK U ROUND STANJE JE OPTMIZACIJA ZAHVALJUJUCI PRESHIFT_FLAG-u
                state_next <= ROUND;        -- MOZE DA PREDJE DIREKTNO U ROUND ne mora u NORM
                norm_en <= '1';
                norm_ctrl <= "11"; --ucita vrednost u normalizacioni registar
                if(preshift_flag_s='1') then
                  incr_decr_ctrl <= "10"; --umanji eksponent za 1
                  preshift_flag_next <= '0';
                end if;
              end if;
            end if;
            
            --*************************************** NORM ******************************************
            when NORM =>
              case input_comb_s is
                when "11" =>
                  --result in normalized range
                  norm_en <= '1';
                  state_next <= ROUND;
                  
                  if(hidden_value_s="10") then
                    if(unsigned(norm_exp)=254) then  --ovde treba norm_exp
                      input_comb_next <= "10"; --inf combination
                      state_next <= NORM;
                      incr_decr_ctrl <= "01"; --increment exponent
                      of_flag_next <= '1';
                      nx_flag_next <= '1';
                    else
                      --shift 0 into fraction in norm block
                      norm_ctrl <= "10";
                      norm_d0_fsm <= '0';
                      incr_decr_ctrl <= "01"; --increment exponent
                      
                    end if;
                    hidden_value_next <= "01";
                  else
                    --hidden value 11 01 00
                    incr_decr_ctrl <= "00"; --hold exponent value unchanged
                  end if;
                when "01" =>
                  --result qNaN
                  incr_decr_en <= '0'; --set exponent to all ones
                  mres_sel <= '0'; --set input to norm_reg from BIG_ALU
                  norm_en <= '1';
                  norm_ctrl <= "10";
                  norm_d0_fsm <= '1';
                  res_sign_next <= '0';
                  state_next <= ROUND;
                when "10" =>
                  --result inf
                  incr_decr_en <= '0'; --set exponent to all ones
                  norm_en <= '1';
                  norm_ctrl <= "11";
                  norm_d0_fsm <= '1';
                  mres_sel <= '0';
                  state_next <= ROUND;
                when others =>
                  --result zero
                  round_en <= '0';
                  output_reg_en <= '1';
                  state_next <= READY;
              end case;
          
            --*************************************** ROUND ******************************************
            when ROUND => 
              round_en <= '1';
              nx_flag_next <= nx_flag_s or nx_flag_in;
              if(round_rdy='1') then
                if(round_carry='1') then
                  hidden_value_next <= "10";
                  state_next <= NORM;
                  norm_en <= '1';
                  norm_ctrl <= "11";
                  mres_sel <= '1';
                else
                  if(unsigned(norm_exp)=0) then
                    input_comb_next <= "00";
                    state_next <= NORM;
                    uf_flag_next <= '1';
                    nx_flag_next <= '1';
                  else
                    output_reg_en <= '1';
                    state_next <= READY;
                  end if;
                end if;
              end if;
              
            --*************************************** READY ******************************************
            when READY =>
              rdy <= '1';
              state_next <= IDLE;
          
          
            when others =>
              state_next <= IDLE;
        
        end case;
    
    
    end process;
    

end Behavioral;
