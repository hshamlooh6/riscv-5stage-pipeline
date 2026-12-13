library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity WB is
    port (read_data, ALU_result : in std_logic_vector(63 downto 0);
          rd_in : in std_logic_vector(4 downto 0);
          WB_in : in std_logic_vector(1 downto 0);
          wr_en : out std_logic;
          WB_rd : out integer range 0 to 31;
          WB_data : out std_logic_vector(63 downto 0));
end WB;
architecture rtl of WB is
begin
    wr_en <= WB_in(1);
    WB_data <= read_data when WB_in(0) = '1' else ALU_result;
    WB_rd <= to_integer(unsigned(rd_in));
end rtl;
