library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library LIBCPU;
use LIBCPU.unittest.ALL;

entity DMEM is
    Port (
        CLK      : in  STD_LOGIC;
        ADDR     : in  STD_LOGIC_VECTOR(7 downto 0); -- Essa entrada é a saída do RU (2^8 = 256)
		  WRITE_EN : in  STD_LOGIC; -- A leitura no Data Memory é combinacional, mas é escrita é ditado pelo CU
        D_IN     : in  STD_LOGIC_VECTOR(7 downto 0); -- (STA) Essa entrada é a saída do accumulador
		  
		  D_OUT    : out STD_LOGIC_VECTOR(7 downto 0) -- (LDA) Essa saída é uma entrada do acumulador
    );
end DMEM;

architecture Behavioral of DMEM is

    signal RAM : unittestRAMT := unittest_ram;
begin

    process(CLK)
    begin
        if rising_edge(CLK) then
            if WRITE_EN = '1' then
                RAM(to_integer(unsigned(ADDR))) <= D_IN;
            end if;
        end if;
    end process;

    D_OUT <= RAM(to_integer(unsigned(ADDR)));

end architecture Behavioral;
