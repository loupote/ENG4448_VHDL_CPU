library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

library LIBCPU;
use LIBCPU.libcpu.ALL;

entity MUX is
    Port ( SEL         : in  STD_LOGIC;
           ORIGIN_ALU  : in  byte;
           ORIGIN_IMEM : in  byte;
			  
           SAIDA       : out  byte  -- Saída para o banco de registradores RU
			  );
end MUX;

architecture Behavioral of MUX is
begin
    with SEL select
        SAIDA <= ORIGIN_ALU   when rmALU,
                 ORIGIN_IMEM  when rmIMEM,
                 (others => '0') when others;
end Behavioral;

