library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

library LIBCPU;
use LIBCPU.libcpu.ALL;


entity tb_Processor is
end tb_Processor;

architecture sim of tb_Processor is

    -- Signal declarations for the processor inputs/outputs
    signal CLK      : STD_LOGIC;

begin

    -- Instantiate the Processor
    uut: entity work.Processor
        port map (
            CLK      => CLK
        );

    -- Clock process
    clk_process: process
    begin
        CLK <= '0'; wait for 10 ns;
        CLK <= '1'; wait for 10 ns;
    end process;

end sim;
