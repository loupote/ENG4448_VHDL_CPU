library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library LIBCPU;
use LIBCPU.libcpu.ALL;

entity CU is
    Port (
        CLK          : in  STD_LOGIC;
        INST         : in  byte;      -- 8-bit instruction: [7:4]=opcode, [3:0]=data alterado durante o FETCH pelo PC++
        FLAGS        : in nibble;
		  
		  -- CONTROLE DOS ENABLES  
		  RU_EN        : out STD_LOGIC; -- Enable para escrever no RU            --> RU
		  REG_ID       : out nibble;    -- Registrador cujo valor nos interessa  --> RU
        ACC_EN       : out STD_LOGIC; -- Enable para escrever no acumulador    --> ACCUM
        DMEM_EN      : out STD_LOGIC; -- Enable para escrever na RAM           --> DMEM
		  FLAGS_EN     : out STD_LOGIC; -- Enable para escrever no FLAGS         --> FLAGS
        
		  IALU         : out nibble;    -- Instrução para o ALU                  --> ALU
		  
		  -- CONTROLE DOS SELETORES
		  MUX1_SEL     : out STD_LOGIC; -- Selecao do multiplexador1             --> MUX1
		  MUX2_SEL     : out crumb      -- Selecao do multiplexador2             --> MUX2
    );
end CU;

architecture Behavioral of CU is
    type STATE_TYPE is (FETCH, EXECUTE);
    signal state, next_state : STATE_TYPE := FETCH;
	 
	 signal CIR, next_CIR : byte := (others => '0'); --Permite lidar com instruções de duas linhas (load imediate, saltos)
	 -- Esse sinal se torna a instrução de referência, e o INST (entrada) já olha uma instrução pra frente
	 
    signal OPCODE, DATA : nibble;
	 
	 signal COND_SALTO : std_logic;
	 
begin

    OPCODE <= CIR(7 downto 4);
	 DATA <= CIR(3 downto 0);
	 
	 -- Para os saltos
	 with DATA select
		 COND_SALTO <= '1'                    when bB,
							  FLAGS(fZERO)         when bBZ,
							  not FLAGS(fZERO)     when bBNZ,
							  FLAGS(fCARRY)        when bBCS,
							  not FLAGS(fCARRY)    when bBCC,
							  not FLAGS(fOVERFLOW) when bBLT,
							  FLAGS(fOVERFLOW)     when bBGE,
							  '0'                  when others;
						  

	 process (CLK)
    begin
      if rising_edge(CLK) then
			state <= next_state;
			CIR <= next_CIR;
			-- Explicação do rising_edge do FETCH para o EXECUTE:
			-- 1. CIR vale a instruçao atual armazenada no next_CIR,
			-- 2. No mesmo tempo, PC foi incrementdo dentro do RU,
			-- o que já atualiza INST combinacionalmente para a próxima instrução
      end if;
    end process;
	 
	 
    process(state, CIR, OPCODE, DATA, INST) -- Processo COMBINACIONAL, impede incrementar o PC sem fim dentro de um clock
    begin
        -- Reseta todos os enables para evitar problemas de escritas inesperadas
        ACC_EN  <= '0';
		  RU_EN <= '0';
        DMEM_EN <= '0';
		  FLAGS_EN <= '0';
		  
		  REG_ID <= DATA; -- O RU disponibiliza o valor do registrador correspondente (veja RU)
		  
 
        case state is

            ----------------------------------------------------------------
            when FETCH =>
            ----------------------------------------------------------------
					 -- Ao chegar no FETCH, o PC vai ser incrementado, e combinacionalmente o INST será alterado,
					 -- Se colocando uma instrução para a frente do CIR
					 
                -- Preparação do increment do Program Counter r15 (alteração efetiva no próximo clock, no EXECUTE)
					 REG_ID <= rPC; -- O RU disponibiliza o valor atual do PC
                IALU    <= aINC;     -- Instrução de incrementaçao do PC pelo ALU combinacional
					 MUX1_SEL <= rmALU;   -- O MUX direciona o PC incrementado para o RU
					 RU_EN <= '1';        -- Autoriza a escrita no RU
					 -- Mas o RU escreverá apenas na próxima borda positiva do clock !
					 
					 next_CIR <= INST;
                next_state <= EXECUTE;
					 
					

            ----------------------------------------------------------------
            when EXECUTE =>
            ----------------------------------------------------------------

                case OPCODE is -- O OPCODE contem os primeiros bits do CIR
						  -- LOAD / STORE ACCUMULATOR
                    when oLDA =>
                        -- LDA: ACC <- DMEM[Rx]
								MUX2_SEL <= amLSU;
                        ACC_EN  <= '1';

                    when oSTA =>
                        -- STA: DMEM[Rx] <- ACC
                        DMEM_EN <= '1';
						  
						  -- LOAD IMMEDIATE
                    when oLDI =>
								-- Tem que entender que o CIR (e então OPCODE) é atrasado de uma instrução
								-- em comparaçao com INST que foi atualizado combinacionalmente do IMEM.
								-- Ou na verdade, pois o CIR é a referência, o INST é adiantado de uma instrução.
								-- Esse atraso acontece porque dentro do processo, no estado FETCH, a atribuição
								-- foi feita antes da incrementação efetiva do PC.
								-- EXEMPLO:
								-- 0100 ....
								-- IIII IIII
								-- Assim no caso, OPCODE vale justamente 0100, enquanto INST vale IIII IIII
								MUX2_SEL <= amIMEM; -- disponibiliza INST (IIII IIII) direto do IMEM para o ACC
								ACC_EN  <= '1';
								
								
								-- Increment PC (r15), como no FETCH
								REG_ID <= rPC;
								IALU    <= aINC;
								MUX1_SEL <= rmALU;
								RU_EN <= '1';
							
						  -- SALTOS
						  when oB =>
								-- EXEMPLO:
								-- 0101 ....
								-- IIII IIII
								
								 -- Independente da condição, se ela é verificada:
								 if COND_SALTO = '1' then
									  -- Take branch
									  REG_ID <= rPC;
									  MUX1_SEL   <= rmIMEM; -- disponibiliza INST (IIII IIII) direto do IMEM para o RU
									  RU_EN <= '1';
								 else
									  -- Increment PC (como no FETCH)
									  REG_ID <= rPC;
									  IALU    <= aINC;
									  MUX1_SEL <= rmALU;
									  RU_EN <= '1';
								 end if;
						  
						  -- GET / SET
						  when oGET =>
								 IALU    <= aB; -- O ALU deixa passar o valor saindo do RU  SEM alteração
								 MUX2_SEL   <= amALU; -- O RU só pode transmitir para o acc pela entrada B do ALU
								 ACC_EN  <= '1'; -- O accumulador deixa ser sobrescrito
								 
						  when oSET =>
								 IALU    <= aA; -- O ALU deixa passar o valor saindo do acumulador SEM alteração
								 MUX1_SEL   <= rmALU;
								 RU_EN <= '1';
						  
						  -- ARITMETICAS
						  when oADD =>
								 IALU    <= aADD;
								 MUX2_SEL <= amALU;
								 ACC_EN <= '1';
								 FLAGS_EN <= '1';
								 
						  when oSUB =>
								 IALU    <= aSUB;
								 MUX2_SEL <= amALU;
								 ACC_EN <= '1';
								 FLAGS_EN <= '1';
						  
						  when oINC =>
								 IALU    <= aINC;
								 MUX1_SEL <= rmALU;
								 RU_EN <= '1';
								 FLAGS_EN <= '1';
						
						  when oDEC =>
								 IALU    <= aDEC;
								 MUX1_SEL <= rmALU;
								 RU_EN <= '1';
								 FLAGS_EN <= '1';
								 
						  
						  --LOGICA
						  when oAND =>
								 IALU    <= aAND;
								 MUX2_SEL <= amALU;
								 ACC_EN <= '1';
								 
						  when oOR =>
								 IALU    <= aOR;
								 MUX2_SEL <= amALU;
								 ACC_EN <= '1';
								 
						  when oXOR =>
								 IALU    <= aXOR;
								 MUX2_SEL <= amALU;
								 ACC_EN <= '1';
								 
						  when oSHFT =>
								 IALU    <= aSHFT;
								 MUX2_SEL <= amALU;
								 ACC_EN <= '1';
								 FLAGS_EN <= '1';
						  
						  -- INSTRUCAO NAO IDENTIFICADA
                    when others =>
                        ACC_EN  <= '0';
                        DMEM_EN <= '0';
                        IALU    <= (others => '0');

                end case;
						
					 next_CIR <= CIR;
                next_state <= FETCH;
					 
        end case;
    end process;
end Behavioral;
