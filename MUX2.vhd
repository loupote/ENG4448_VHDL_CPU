library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

library LIBCPU;
use LIBCPU.libcpu.ALL;

entity MUX2 is
    Port ( SEL : in  crumb;
           ORIGIN_ALU : in  byte;
			  ORIGIN_DMEM : in  byte;
           ORIGIN_IMEM : in  byte;
			  
           SAIDA : out  byte
			  );
end MUX2;

architecture Behavioral of MUX2 is
begin
    with SEL select
        SAIDA <= ORIGIN_ALU   when amALU,
                 ORIGIN_DMEM  when amLSU,
					  ORIGIN_IMEM  when amIMEM,
                 (others => '0') when others;
end Behavioral;

