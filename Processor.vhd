library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

library LIBCPU;
USE LIBCPU.libcpu.ALL;

entity Processor is
    port (
        CLK      : in std_logic
    );
end entity Processor;

architecture structural of Processor is

    --------------------------------------------------------------------------
    -- Component Declarations
    --------------------------------------------------------------------------
	 -- 2


    component MUX2 is
        Port ( SEL         : in  crumb;
               ORIGIN_ALU  : in  byte;
               ORIGIN_DMEM : in  byte;
               ORIGIN_IMEM : in  byte;
               SAIDA       : out  byte);
    end component;

    component MUX is
        Port ( SEL         : in  STD_LOGIC;
               ORIGIN_ALU  : in  byte;
               ORIGIN_IMEM : in  byte;
               SAIDA       : out  byte);
    end component;

    component IMEM is
        port (
            INS_ADDR       : in  STD_LOGIC_VECTOR(7 downto 0);
            DATA           : out STD_LOGIC_VECTOR(7 downto 0)
        );
    end component;

    component CU is
        port (
            CLK          : in  STD_LOGIC;
            INST         : in  byte;
            FLAGS        : in nibble;
            RU_EN        : out STD_LOGIC;
            ACC_EN       : out STD_LOGIC;
            DMEM_EN      : out STD_LOGIC;
				FLAGS_EN     : out STD_LOGIC;
            IALU         : out nibble;
            REG_ID       : out nibble;
            MUX1_SEL     : out STD_LOGIC;
            MUX2_SEL     : out crumb
        );
    end component;

    component RU is
        port (
            CLK             : in  STD_LOGIC;
            WRITE_EN        : in  STD_LOGIC;
            REG_ID          : in  nibble;
            VALUE           : in byte;
            RU_OUT          : out byte
        );
    end component;

    component ALU is
        port (
            OPCODE     : in  nibble; 
            A          : in  byte;   
            B          : in  byte;   
            Z          : out byte;   
            FLAGS      : out nibble
        );
    end component;

    component DMEM is
        Port (
            CLK      : in  STD_LOGIC;
            ADDR     : in  STD_LOGIC_VECTOR(7 downto 0);
            WRITE_EN : in  STD_LOGIC;
            D_IN     : in  STD_LOGIC_VECTOR(7 downto 0);
            D_OUT    : out STD_LOGIC_VECTOR(7 downto 0)
        );
    end component;

    component ACCUM is
        Port (
            CLK          : in  STD_LOGIC;
            WRITE_EN     : in  STD_LOGIC;
            ACC_IN       : in  byte;
            ACC_OUT      : out byte
        );
    end component;

    component FLAGS_ENTITY is
        Port (
            CLK       : in  STD_LOGIC;
            WRITE_EN  : in  STD_LOGIC;
            FLAGS_IN  : in  nibble;
            FLAGS_OUT : out nibble
        );
    end component;

    --------------------------------------------------------------------------
    -- Internal Signals
    --------------------------------------------------------------------------
    signal addr       : std_logic_vector(7 downto 0);  -- IMEM address from CU
    signal imem_out   : byte;                          -- Instruction from IMEM
    signal flags      : nibble;                        -- Flags from ALU to CU
    signal ru_en      : std_logic;                     -- CU -> RU
    signal acc_en     : std_logic;                     -- CU -> ACC
    signal dmem_en    : std_logic;                     -- CU -> DMEM
	 signal flags_en   : std_logic;                     -- CU -> FLAGS
    signal ialu       : nibble;                        -- CU -> ALU
    signal reg_id     : nibble;                        -- CU -> RU
    signal mux1_sel   : std_logic;                     -- CU -> MUX1
    signal mux2_sel   : crumb;                         -- CU -> MUX2
    signal ru_out     : byte;                          -- RU output
    signal acc_out    : byte;                          -- ACC output
    signal dmem_out   : byte;                          -- DMEM output
    signal mux1_out   : byte;                          -- MUX1 output -> RU
    signal mux2_out   : byte;                          -- MUX2 output -> ACC
    signal alu_z      : byte;                          -- ALU output
    signal alu_flags  : nibble;                        -- ALU flags

begin

    --------------------------------------------------------------------------
    -- Instruction Memory
    --------------------------------------------------------------------------
    imem1 : IMEM
        port map (
            INS_ADDR => ru_out,
            DATA     => imem_out
        );

    --------------------------------------------------------------------------
    -- Control Unit
    --------------------------------------------------------------------------
    cu1 : CU
        port map (
            CLK      => CLK,
            INST     => imem_out,
            FLAGS    => flags,
            RU_EN    => ru_en,
            ACC_EN   => acc_en,
            DMEM_EN  => dmem_en,
				FLAGS_EN => flags_en,
            IALU     => ialu,
            REG_ID   => reg_id,
            MUX1_SEL => mux1_sel,
            MUX2_SEL => mux2_sel
        );

    --------------------------------------------------------------------------
    -- Register Unit
    --------------------------------------------------------------------------
    ru1 : RU
        port map (
            CLK      => CLK,
            WRITE_EN => ru_en,
            REG_ID   => reg_id,
            VALUE    => mux1_out,
            RU_OUT   => ru_out
        );

    --------------------------------------------------------------------------
    -- Data Memory
    --------------------------------------------------------------------------
    dmem1 : DMEM
        port map (
            CLK      => CLK,
            ADDR     => ru_out,
            WRITE_EN => dmem_en,
            D_IN     => acc_out,
            D_OUT    => dmem_out
        );

    --------------------------------------------------------------------------
    -- ALU
    --------------------------------------------------------------------------
    alu1 : ALU
        port map (
            OPCODE => ialu,
            A      => acc_out,
            B      => ru_out,
            Z      => alu_z,
            FLAGS  => alu_flags
        );

    --------------------------------------------------------------------------
    -- Accumulator
    --------------------------------------------------------------------------
    accum1 : ACCUM
        port map (
            CLK      => CLK,
            WRITE_EN => acc_en,
            ACC_IN   => mux2_out,
            ACC_OUT  => acc_out
        );

    --------------------------------------------------------------------------
    -- Flags Register
    --------------------------------------------------------------------------
    flags1 : FLAGS_ENTITY
        port map (
            CLK       => CLK,
				WRITE_EN  => flags_en,
            FLAGS_IN  => alu_flags,
            FLAGS_OUT => flags
        );

    --------------------------------------------------------------------------
    -- Multiplexers
    --------------------------------------------------------------------------
    mux1_inst : MUX
        port map (
            SEL         => mux1_sel,
            ORIGIN_ALU  => alu_z,
            ORIGIN_IMEM => imem_out,
            SAIDA       => mux1_out
        );

    mux2_inst : MUX2
        port map (
            SEL         => mux2_sel,
            ORIGIN_ALU  => alu_z,
            ORIGIN_DMEM => dmem_out,
            ORIGIN_IMEM => imem_out,
            SAIDA       => mux2_out
        );

end architecture;
