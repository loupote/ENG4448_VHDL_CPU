library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.libcpu.all;

entity SSD is
  port(clk, en, we : in std_logic;
       addr: in byte;
       d_in: in byte;
       d_out: out byte;
       j1: out std_logic_vector(3 downto 0);
       j2: out std_logic_vector(3 downto 0)
       );
end entity;

-- SSD driver
-- Cycles display every 5000 cycles (1ms)
architecture Behavioral of SSD is
  signal reg: byte := "00000000";

  signal char_count: integer range 0 to 4999 := 0;
  signal char_state: std_logic := '0';
  signal ssd: std_logic_vector(6 downto 0);
begin
  process(clk) is
  begin
    if rising_edge(clk) then
      if en = '1' and we = '1' then
        reg <= d_in;
      end if;
    
      if char_count = 4999 then
        char_state <= not char_state;
        char_count <= 0;
        
        -- char_state '1' means right display
        if char_state = '1' then
          ssd <= hex2ssd(reg(3 downto 0));
        else
          ssd <= hex2ssd(reg(7 downto 4));
        end if;
      else
        char_count <= char_count + 1;
      end if;
    end if;
  end process;
  
  d_out <= reg;
  j1 <= ssd(3 downto 0);
  j2 <= char_state & ssd(6 downto 4);
end architecture;
