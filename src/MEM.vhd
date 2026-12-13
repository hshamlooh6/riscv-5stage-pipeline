library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEM is
    port (clk : in std_logic;
          pc_branch_in, ALU_result_in : in std_logic_vector(63 downto 0);
          branch_flag : in std_logic;
          write_data : in std_logic_vector(63 downto 0);
          rd_in : in std_logic_vector(4 downto 0);
          WB_in : in std_logic_vector(1 downto 0);
          M_in : in std_logic_vector(3 downto 0);
          PCSrc : out std_logic;
          pc_branch_out, read_data, ALU_result_out : out std_logic_vector(63 downto 0);
          rd_out : out std_logic_vector(4 downto 0);
          WB_out : out std_logic_vector(1 downto 0));
end MEM;
architecture rtl of MEM is
begin
    PCSrc <= M_in(2) and branch_flag;
    pc_branch_out <= pc_branch_in;
    DM : entity work.data_memory port map(clk => clk, MemRead => M_in(1), MemWrite => M_in(0), WordAccess => M_in(3), address => ALU_result_in, write_data => write_data, read_data => read_data);
    ALU_result_out <= ALU_result_in; rd_out <= rd_in; WB_out <= WB_in;
end rtl;
