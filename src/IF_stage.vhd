library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity IF_stage is
    port (
        clk : in std_logic;
        reset : in std_logic := '0';
        PCSrc : in std_logic;
        pc_branch : in std_logic_vector(63 downto 0);
        PC_out : out std_logic_vector(63 downto 0);
        instr_out : out std_logic_vector(31 downto 0)
    );
end IF_stage;
architecture rtl of IF_stage is
    signal pc : std_logic_vector(63 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then pc <= (others => '0'); -- set PC to 0
            elsif PCSrc = '1' then pc <= pc_branch; -- branch taken: PC = branch target
            else pc <= std_logic_vector(unsigned(pc) + 4); -- next instruction: PC = PC + 4
            end if;
        end if;
    end process;
    IM : entity work.instruction_memory
        port map(
            address => pc, -- address of the instruction to fetch
            instruction => instr_out); -- 32-bit instruction at that address

    PC_out <= pc; -- address of the current instruction
end rtl;
