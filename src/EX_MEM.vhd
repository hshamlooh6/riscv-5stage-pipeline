library ieee;
use ieee.std_logic_1164.all;

-- EX_MEM pipeline register: 204 bits.
entity EX_MEM is
    port (
        clk             : in  std_logic;
        reset           : in  std_logic;
        pc_branch_in    : in  std_logic_vector(63 downto 0);
        ALU_result_in   : in  std_logic_vector(63 downto 0);
        write_data_in   : in  std_logic_vector(63 downto 0);
        branch_flag_in  : in  std_logic;
        rd_in           : in  std_logic_vector(4 downto 0);
        WB_in           : in  std_logic_vector(1 downto 0);
        M_in            : in  std_logic_vector(3 downto 0);
        pc_branch_out   : out std_logic_vector(63 downto 0);
        ALU_result_out  : out std_logic_vector(63 downto 0);
        write_data_out  : out std_logic_vector(63 downto 0);
        branch_flag_out : out std_logic;
        rd_out          : out std_logic_vector(4 downto 0);
        WB_out          : out std_logic_vector(1 downto 0);
        M_out           : out std_logic_vector(3 downto 0)
    );
end EX_MEM;

architecture rtl of EX_MEM is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pc_branch_out   <= (others => '0');
                ALU_result_out  <= (others => '0');
                write_data_out  <= (others => '0');
                branch_flag_out <= '0';
                rd_out          <= (others => '0');
                WB_out          <= (others => '0');
                M_out           <= (others => '0');
            else
                pc_branch_out   <= pc_branch_in;
                ALU_result_out  <= ALU_result_in;
                write_data_out  <= write_data_in;
                branch_flag_out <= branch_flag_in;
                rd_out          <= rd_in;
                WB_out          <= WB_in;
                M_out           <= M_in;
            end if;
        end if;
    end process;
end rtl;
