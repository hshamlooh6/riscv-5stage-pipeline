library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity regfile_64_bit is
    port (clk, wr_en : in std_logic;
          rs1, rs2, rd : in integer range 0 to 31;
          WB : in std_logic_vector(63 downto 0);
          rd1, rd2 : out std_logic_vector(63 downto 0));
end regfile_64_bit;

architecture behavioral of regfile_64_bit is
    type reg_array is array (0 to 31) of std_logic_vector(63 downto 0);
    signal registers : reg_array := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if wr_en = '1' and rd /= 0 then registers(rd) <= WB; end if;
        end if;
    end process;
    rd1 <= registers(rs1);
    rd2 <= registers(rs2);
end behavioral;
