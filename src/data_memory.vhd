library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_memory is
    port (
        clk, MemRead, MemWrite, WordAccess : in std_logic;
        address, write_data : in std_logic_vector(63 downto 0);
        read_data : out std_logic_vector(63 downto 0)
    );
end data_memory;

architecture rtl of data_memory is

    type ram_type is array (0 to 31)
        of std_logic_vector(63 downto 0);

    signal ram : ram_type := (others => (others => '0'));

    signal idx : integer range 0 to 31;
    signal valid_address : std_logic;
    signal selected_word : std_logic_vector(31 downto 0);

begin

    idx <= to_integer(unsigned(address) / 8)
        when unsigned(address) / 8 <= 31
        else 0;

    valid_address <= '1' when
        unsigned(address) / 8 <= 31 and
        address(1 downto 0) = "00" and
        (WordAccess = '1' or
        (WordAccess = '0' and address(2) = '0'))
        else '0';

    -- Store
    process(clk)
    begin
        if rising_edge(clk) then
            if MemWrite = '1' and valid_address = '1' then

                if WordAccess = '0' then
                    ram(idx) <= write_data; -- SD

                elsif address(2) = '0' then
                    ram(idx)(31 downto 0) <=
                        write_data(31 downto 0); -- SW Low

                else
                    ram(idx)(63 downto 32) <=
                        write_data(31 downto 0); -- SW High

                end if;
            end if;
        end if;
    end process;

    selected_word <= ram(idx)(31 downto 0)
        when address(2) = '0'
        else ram(idx)(63 downto 32);

    -- Load
    process(MemRead, valid_address, WordAccess,
            selected_word, ram, idx)
    begin

        read_data <= (others => '0');

        if MemRead = '1' and valid_address = '1' then

            if WordAccess = '1' then
                read_data <= std_logic_vector(
                    resize(signed(selected_word), 64)
                ); -- LW

            else
                read_data <= ram(idx); -- LD

            end if;
        end if;
    end process;

end rtl;
