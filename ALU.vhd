library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library LIBCPU;
USE LIBCPU.libcpu.ALL;

entity ALU is
    Port ( 
        OPCODE     : in  nibble; 
        A          : in  byte;   
        B          : in  byte;   
        
        Z          : out byte;   
		  FLAGS : out nibble  -- 4 Flags
    );
end ALU;

architecture Behavioral of ALU is
begin

    process(OPCODE, A, B)
        -- Variáveis auxiliares para cálculo
        variable v_A, v_B  : unsigned(7 downto 0);
        variable v_Res_9   : unsigned(8 downto 0); -- 9 bits para pegar o Carry
        variable v_Res_8   : unsigned(7 downto 0);
        variable v_Shift   : integer;
        
        -- Variáveis para facilitar a leitura das fórmulas de Overflow
        variable bit_A, bit_B, bit_R : std_logic;
        
    begin
        -- Conversão das entradas para unsigned para poder somar/subtrair
        v_A := unsigned(A);
        v_B := unsigned(B);
        v_Res_9 := (others => '0');
        
		-- Zera os flags antes do cálculo
        FLAGS(fCARRY)<= '0';
        FLAGS(fOVERFLOW) <= '0';

        case OPCODE is
				when aA =>
					v_Res_9 := resize(v_A, 9);
					
				when aB =>
					v_Res_9 := resize(v_B, 9);
					
            when aADD => 
                v_Res_9 := resize(v_A, 9) + resize(v_B, 9);
                FLAGS(fCARRY) <= v_Res_9(8); 

                -- Se A e B tem mesmo sinal, e o resultado tem sinal diferente = Overflow
                bit_A := A(7);
				bit_B := B(7);
				bit_R := std_logic(v_Res_9(7));
                if ((bit_A xnor bit_B) = '1') and ((bit_A xor bit_R) = '1') then
                    FLAGS(fOVERFLOW) <= '1';
                end if;

            when aSUB => 
                v_Res_9 := resize(v_A, 9) - resize(v_B, 9);
                FLAGS(fCARRY)<= not v_Res_9(8); 

                -- Overflow SUBTRAÇÃO: (A xor B) and (A xor R)
                bit_A := A(7);
				bit_B := B(7);
				bit_R := std_logic(v_Res_9(7));
                if ((bit_A xor bit_B) = '1') and ((bit_A xor bit_R) = '1') then
                    FLAGS(fOVERFLOW) <= '1';
                end if;
                
            when aINC => 
                -- inc rd (rd vem na entrada B)
                v_Res_9 := resize(v_B, 9) + 1;
					 FLAGS(fCARRY) <= v_Res_9(8);
                -- Overflow se era 127 e virou negativo
                if (B = "01111111") then
					FLAGS(fOVERFLOW) <= '1';
				end if;
                
            when aDEC => 
                v_Res_9 := resize(v_B, 9) - 1;
					 FLAGS(fCARRY) <= v_Res_9(8);
                -- Overflow se era -128 (10000000)
                if (B = "10000000") then
					FLAGS(fOVERFLOW) <= '1';
				end if;


            when aAND =>
                v_Res_9 := resize(v_A and v_B, 9);
                
            when aOR =>
                v_Res_9 := resize(v_A or v_B, 9);
                
            when aXOR =>
                v_Res_9 := resize(v_A xor v_B, 9);
                
            when aSHFT =>
                if signed(B) > 0 then
                    -- Shift Left
                    v_Shift := to_integer(signed(B));
						  FLAGS(fCARRY) <= A(7);  -- bit deslocado para fora
                    if v_Shift < 8 then
                        v_Res_9 := resize(shift_left(v_A, v_Shift), 9);
                    else
                        v_Res_9 := (others => '0');
                    end if;
                elsif signed(B) < 0 then
                    -- Shift Right
                    v_Shift := to_integer(-signed(B)); -- Pega o valor absoluto
						  FLAGS(fCARRY) <= A(0);  -- bit deslocado para fora
                    if v_Shift < 8 then
                        v_Res_9 := resize(shift_right(v_A, v_Shift), 9);
                    else
                        v_Res_9 := (others => '0');
                    end if;
                else
                    -- Se B é 0, não faz nada
                    v_Res_9 := resize(v_A, 9);
                end if;


            when others =>
                v_Res_9 := (others => '0');
        end case;

        -- SAÍDAS

        v_Res_8 := v_Res_9(7 downto 0);
        Z <= std_logic_vector(v_Res_8);

        -- Flag Zero
        if v_Res_8 = 0 then
            FLAGS(fZERO) <= '1';
        else
            FLAGS(fZERO) <= '0';
        end if;

        -- Flag Negative
        FLAGS(fNEG) <= std_logic(v_Res_8(7));
        
    end process;

end Behavioral;