library ieee;
use ieee.std_logic_1164.all;

-- MEM_WB pipeline register: 135 bits.
entity MEM_WB is
    port (
        clk   : in std_logic;
        reset : in std_logic;
        read_data_in        : in  std_logic_vector(63 downto 0);
        ALU_result_in       : in  std_logic_vector(63 downto 0);
        rd_in               : in  std_logic_vector(4 downto 0);
        WB_in               : in  std_logic_vector(1 downto 0);
        read_data_out       : out std_logic_vector(63 downto 0);
        ALU_result_out      : out std_logic_vector(63 downto 0);
        rd_out              : out std_logic_vector(4 downto 0);
        WB_out              : out std_logic_vector(1 downto 0)
    );
end MEM_WB;

architecture rtl of MEM_WB is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                read_data_out       <= (others => '0');
                ALU_result_out      <= (others => '0');
                rd_out              <= (others => '0');
                WB_out              <= (others => '0');
            else
                read_data_out       <= read_data_in;
                ALU_result_out      <= ALU_result_in;
                rd_out              <= rd_in;
                WB_out              <= WB_in;
            end if;
        end if;
    end process;
end rtl;
