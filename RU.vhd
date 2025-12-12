library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library LIBCPU;
USE LIBCPU.libcpu.ALL;

-- 8-bit Register Unit with 16 registers
entity RU is
    Port (
        CLK             : in  STD_LOGIC;
		  
		  -- A leitura no Data Memory é combinacional, mas a escrita é ditada pelo CU por meio de um ENABLE
		  WRITE_EN        : in  STD_LOGIC; -- Sobrescrita?
		  REG_ID          : in  nibble; -- Em qual registrador?
		  VALUE           : in byte; -- Com qual valor?
		  
		  RU_OUT          : out byte -- Essa saída é a entrada do DMEM ou a entrada B do ALU
    );
end entity RU;

architecture Behavioral of RU is

    type reg_array is array(0 to 15) of byte;
    signal REG_SET : reg_array := (others => (others => '0'));
	 
begin

    -- Synchronous write
    process(CLK)
    begin
        if rising_edge(CLK) then
				if WRITE_EN = '1' then
					REG_SET(to_integer(unsigned(REG_ID))) <= VALUE;
				end if;
        end if;
    end process;

    -- Combinational read
    RU_OUT <= REG_SET(to_integer(unsigned(REG_ID)));

end architecture;
