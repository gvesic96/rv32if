library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity data_path is
   generic (DATA_WIDTH : positive := 32);
   port(
      -- ********* Globalna sinhronizacija ******************
      clk                 : in  std_logic;
      reset               : in  std_logic;
      -- ********* Interfejs ka Memoriji za instrukcije *****
      instr_mem_address_o : out std_logic_vector(31 downto 0);
      instr_mem_read_i    : in  std_logic_vector(31 downto 0);
      instruction_o       : out std_logic_vector(31 downto 0);
      -- ********* Interfejs ka Memoriji za podatke *****
      data_mem_address_o  : out std_logic_vector(31 downto 0);
      data_mem_write_o    : out std_logic_vector(31 downto 0);
      data_mem_read_i     : in  std_logic_vector(31 downto 0);
      -- ********* Kontrolni signali ************************
      mem_to_reg_i        : in  std_logic;
      alu_op_i            : in  std_logic_vector(4 downto 0);
      pc_next_sel_i       : in  std_logic;
      alu_src_b_i         : in  std_logic;
      alu_src_a_i         : in  STD_LOGIC;
      rd_we_i             : in  std_logic;
      lui_sel_i           : in STD_LOGIC;
      jal_sel_i           : in STD_LOGIC;
      jalr_sel_i          : in STD_LOGIC;
      data_src_sel_i      : in STD_LOGIC;
        --fpu kontrolni signali
      fp_mem_to_reg_i     : in STD_LOGIC;
      fpu_start_i         : in STD_LOGIC;
      fpu_op_sel_i        : in STD_LOGIC_VECTOR(1 downto 0);
      
      fp_rd_we_i          : in STD_LOGIC;
        --signal za zaustavljanje rada PC-a
      pc_en_i             : in STD_LOGIC;
      
      -- ********* Statusni signali *************************
      branch_condition_o  : out std_logic;
      fpu_rdy_o           : out STD_LOGIC;
      fpu_fflags_o            : out STD_LOGIC_VECTOR(4 downto 0)
    -- ******************************************************
      );

end entity;


architecture Behavioral of data_path is
   --**************REGISTRI*********************************   
   signal pc_reg_s, pc_next_s                   : std_logic_vector (31 downto 0);
   --********************************************************
   --**************SIGNALI***********************************
   signal reset_inv_s                     : STD_LOGIC; --invertovani reset potreban za rad FPUa
   signal instruction_s                         : std_logic_vector(31 downto 0);
   signal funct3_s                              : STD_LOGIC_VECTOR(2 downto 0);
   signal pc_adder_s                            : std_logic_vector(31 downto 0);
   signal branch_adder_s                        : std_logic_vector(31 downto 0);
   signal rs1_data_s, rs2_data_s, rd_data_s     : std_logic_vector(31 downto 0);
   signal immediate_extended_s, extended_data_s : std_logic_vector(31 downto 0);
   signal rd_value_s, rd_value_2_s              : std_logic_vector(31 downto 0);
   signal branch_value_s, rd_value_s1           : STD_LOGIC_VECTOR(31 downto 0);
   signal data_mem_write_s                      : STD_LOGIC_VECTOR(31 downto 0);
   
   --FPU signali
   signal fp_rs1_data_s, fp_rs2_data_s  : STD_LOGIC_VECTOR(31 downto 0);
   signal fp_rd_data_s                  : STD_LOGIC_VECTOR(31 downto 0);
   signal fpu_result_s                   : STD_LOGIC_VECTOR(31 downto 0);
   
   -- AlU signali   
   signal alu_zero_s, alu_of_o_s                : std_logic;
   signal b_s, a_s                              : std_logic_vector(31 downto 0);
   signal alu_result_s                          : std_logic_vector(31 downto 0);
   --Signali grananja (eng. branch signals).   
   signal bcc                                   : std_logic;
--********************************************************
begin

   --***********Sekvencijalna logika**********************   
   pc_proc : process (clk) is
   begin
      if (rising_edge(clk)) then
         if (reset = '0')then
            pc_reg_s <= (others => '0');
         else
            if(pc_en_i = '1') then 
              pc_reg_s <= pc_next_s;
            end if;
         end if;
      end if;
   end process;
   --*****************************************************

   --***********Kombinaciona logika***********************
   bcc <= instruction_s(12);
   funct3_s <= instruction_s(14 downto 12);

   -- sabirac za uvecavanje programskog brojaca (sledeca instrukcija)
   pc_adder_s     <= std_logic_vector(unsigned(pc_reg_s) + to_unsigned(4, DATA_WIDTH));
   -- sabirac za uslovne skokove
   branch_adder_s <= std_logic_vector(unsigned(immediate_extended_s) + unsigned(pc_reg_s));

   -- Provera uslova skoka --komparator
   --branch_condition_o <= '1' when a_s = b_s else
   --                      '0';
   
   --komparatorski blok koji odredjuje ispunjenost uslova skoka - branch instructions
   comparator_block: process(funct3_s, a_s, b_s) is
     begin
        branch_condition_o <= '0';
        case(funct3_s) is
           when "000" =>  --BEQ
              if(a_s = b_s) then
                 branch_condition_o <= '1';
              end if;
           when "001" =>  --BNE
              if(not(a_s = b_s)) then
                 branch_condition_o <= '1';
              end if;
           when "100" =>  --BLT
              if(signed(a_s) < signed(b_s)) then
                 branch_condition_o <= '1';
              end if;
           when "101" =>  --BGE
              if((signed(a_s) > signed(b_s)) or (signed(a_s) = signed(b_s))) then
                 branch_condition_o <= '1';
              end if;
           when "110" =>  --BLTU
              if(unsigned(a_s) < unsigned(b_s)) then
                 branch_condition_o <= '1';
              end if;
           when "111" =>  --BGEU
              if((unsigned(a_s) > unsigned(b_s)) or (unsigned(a_s) = unsigned(b_s))) then
                 branch_condition_o <= '1';
              end if;
           when others =>
              branch_condition_o <= '0';
        end case;
     end process;

   -- MUX koji odredjuje sledecu vrednost za programski brojac.
   -- Ako se ne desi skok programski brojac se uvecava za 4.
   with pc_next_sel_i select
      pc_next_s <= pc_adder_s when '0',
      branch_value_s          when others;

    rd_value_s1 <= rd_value_s(31 downto 1) & '0'; --ocistio bit na najnizem mestu, u slucaju JALR zamenio sa NULOM !
   -- MUX koji odredjuje sledecu vrednost za programski brojac u slucajevima JAL i JALR instrukcija
   with jalr_sel_i select
      branch_value_s <= branch_adder_s when '0',
      rd_value_s1          when others;

   
   -- MUX koji odredjuje sledecu vrednost za 'b' ulaz ALU jedinice.
   b_s <= rs2_data_s when alu_src_b_i = '0' else
          immediate_extended_s;

    -- MUX koji odredjuje sledecu vrednost za 'a' ulaz ALU jedinice
   a_s <= rs1_data_s when alu_src_a_i = '0' else
                pc_reg_s;
   
   -- Azuriranje a ulaza ALU jedinice
   --a_s <= rs1_data_s;

   -- MUX koji odredjuje sta se upisuje u odredisni registar(rd_data_s) - medjuvrednost u slucaju bez LUI
   rd_value_s <= data_mem_read_i when mem_to_reg_i = '1' else
                alu_result_s;
   
   --MUX koji odredjuje sta se upisuje u f-registre rezultat FPUa ili iz memorije
   fp_rd_data_s <= data_mem_read_i when fp_mem_to_reg_i = '1' else
                fpu_result_s;
   
   -- MUX koji odredjuje sta se upisuje u odredisni registar(rd_data_s) - medjuvrednost kada se uzme u obzir i LUI
   rd_value_2_s <= immediate_extended_s when lui_sel_i = '1' else
                rd_value_s;
                
   -- MUX koji odredjuje sta se upisuje u odredisni registar(rd_data_s) - konacna vrednost kada se uzme u obzir i JAL
   rd_data_s <= pc_adder_s when jal_sel_i = '1' else
                rd_value_2_s;

   -- MUX koji odredjuje sta se upisuje u memoriju podataka DataMemory (iz fp_reg_file ili x_reg_file) - SW / FSW
    data_mem_write_s <= rs2_data_s when data_src_sel_i = '0' else
                fp_rs2_data_s;
 
    
        
   --*****************************************************

   --***********Instanciranja*****************************


    --***********RV32IF*****************************

    fp_register_bank : entity work.register_bank
       generic map (
           WIDTH => 32)
       port map (
           clk           => clk,
           reset         => reset,
           rd_we_i       => fp_rd_we_i,
           rs1_address_i => instruction_s (19 downto 15),
           rs2_address_i => instruction_s (24 downto 20),
           rs1_data_o    => fp_rs1_data_s,
           rs2_data_o    => fp_rs2_data_s,
           rd_address_i  => instruction_s (11 downto 7),
           rd_data_i     => fp_rd_data_s);

    --invertovanje reseta za FPU modul koji je razvijen zasebno
    reset_inv_s <= not reset;

    fpu : entity work.fpu
        generic map(WIDTH => 32,
                    WIDTH_EXP => 8,
                    WIDTH_FRACT => 23,
                    WIDTH_GRS => 3
        )
        port map(clk => clk,
                 rst => reset_inv_s,
                 start => fpu_start_i,
                 op_sel => fpu_op_sel_i,
                 op1 => fp_rs1_data_s,
                 op2 => fp_rs2_data_s,
                 fflags => fpu_fflags_o,
                 rdy => fpu_rdy_o,
                 result => fpu_result_s
        );

    --TREBA PREPRAVITI IMENA SIGNALA !!!!



    --***********RV32I*****************************

   --Registarska banka
   register_bank_1 : entity work.register_bank
      generic map (
         WIDTH => 32)
      port map (
         clk           => clk,
         reset         => reset,
         rd_we_i       => rd_we_i,
         rs1_address_i => instruction_s (19 downto 15),
         rs2_address_i => instruction_s (24 downto 20),
         rs1_data_o    => rs1_data_s,
         rs2_data_o    => rs2_data_s,
         rd_address_i  => instruction_s (11 downto 7),
         rd_data_i     => rd_data_s);


   -- Modul za prosirenje immediate polja instrukcije
   immediate_1 : entity work.immediate
      port map (
         instruction_i        => instruction_s,
         immediate_extended_o => immediate_extended_s
         );

   -- Aritmeticko logicka jedinica
   ALU_1 : entity work.ALU
      generic map (
         WIDTH => DATA_WIDTH)
      port map (
         a_i    => a_s,
         b_i    => b_s,
         op_i   => alu_op_i,
         res_o  => alu_result_s,
         zero_o => alu_zero_s,
         of_o   => alu_of_o_s);

   --*****************************************************

   --***********Ulazi/Izlazi******************************
   -- Ka controlpath-u
   instruction_o       <= instruction_s;
   -- Sa memorijom za instrukcije
   instruction_s       <= instr_mem_read_i;
   -- Sa memorijom za podatke
   instr_mem_address_o <= pc_reg_s;
   data_mem_address_o  <= alu_result_s;
   data_mem_write_o    <= data_mem_write_s;
end architecture;


