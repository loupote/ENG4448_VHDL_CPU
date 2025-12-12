library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library LIBCPU;
USE LIBCPU.libcpu.ALL;

entity ACCUM is
    Port (
        CLK          : in  STD_LOGIC;
        WRITE_EN     : in  STD_LOGIC; -- A leitura no Data Memory é combinacional, mas a escrita é sequencial, e ditada pelo CU
        ACC_IN       : in  byte;      -- Essa entrada corresponde à saida do MUX2
		  
        ACC_OUT      : out byte
    );
end ACCUM;

architecture Behavioral of ACCUM is
    signal ACC : byte := (others => '0');
begin

    process(CLK)
    begin
        if rising_edge(CLK) then
            if WRITE_EN = '1' then
                ACC <= ACC_IN;
            end if;
        end if;
    end process;

    ACC_OUT <= ACC;

end architecture Behavioral;
