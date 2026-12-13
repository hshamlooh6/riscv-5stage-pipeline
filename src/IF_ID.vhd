library ieee;
use ieee.std_logic_1164.all;

entity IF_ID is
    port (
        clk       : in std_logic;
        reset     : in std_logic;
        PC_in     : in std_logic_vector(63 downto 0);
        instr_in  : in std_logic_vector(31 downto 0);
        PC_out    : out std_logic_vector(63 downto 0);
        instr_out : out std_logic_vector(31 downto 0)
    );
end IF_ID;
architecture rtl of IF_ID is
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then

                PC_out    <= (others => '0');
                instr_out <= x"00000013";

            else

                PC_out    <= PC_in;
                instr_out <= instr_in;

            end if;
        end if;
    end process;

end rtl;
