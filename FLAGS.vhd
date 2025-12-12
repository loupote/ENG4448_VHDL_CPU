library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library LIBCPU;
USE LIBCPU.libcpu.ALL;

entity FLAGS_ENTITY is
    Port (
        CLK       : in  STD_LOGIC;
        WRITE_EN  : in  STD_LOGIC;
        FLAGS_IN  : in  nibble;   -- flags calculados pela ALU
		  
        FLAGS_OUT : out nibble    -- flags para a CU
    );
end entity;

architecture Behavioral of FLAGS_ENTITY is

    signal FLAGS : nibble := (others => '0');

begin

    -- Registro síncrono
    process(CLK)
    begin
        if rising_edge(CLK) then
            if WRITE_EN = '1' then
                FLAGS <= FLAGS_IN;
            end if;
        end if;
    end process;

    -- Leitura combinacional
    FLAGS_OUT <= FLAGS;

end Behavioral;
