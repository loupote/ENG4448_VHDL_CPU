library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library LIBCPU;
use LIBCPU.unittest.ALL;

entity IMEM is
    Port (
        INS_ADDR : in  STD_LOGIC_VECTOR(7 downto 0);
        DATA     : out STD_LOGIC_VECTOR(7 downto 0)
    );
end IMEM;

architecture Behavioral of IMEM is
begin

    DATA <= unittest_rom(to_integer(unsigned(INS_ADDR))); -- unittest_rom é o vetor de instruções binarias

end architecture Behavioral;
