library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ID is
    port (clk : in std_logic;
          PC_in : in std_logic_vector(63 downto 0);
          instr_in : in std_logic_vector(31 downto 0);
          wr_en : in std_logic;
          WB_rd : in integer range 0 to 31;
          WB_data : in std_logic_vector(63 downto 0);
          PC_out, data_rs1, data_rs2, imm_out : out std_logic_vector(63 downto 0);
          rd : out std_logic_vector(4 downto 0);
          funct : out std_logic_vector(3 downto 0);
          WB : out std_logic_vector(1 downto 0);
          M : out std_logic_vector(3 downto 0);
          EX : out std_logic_vector(2 downto 0));
end ID;
architecture rtl of ID is
    signal rs1, rs2 : integer range 0 to 31;
begin
    rs1 <= to_integer(unsigned(instr_in(19 downto 15)));
    rs2 <= to_integer(unsigned(instr_in(24 downto 20)));
    rd <= instr_in(11 downto 7);
    funct <= instr_in(30) & instr_in(14 downto 12);
    PC_out <= PC_in;
    CU : entity work.control_unit port map(
        opcode => instr_in(6 downto 0),
        funct3 => instr_in(14 downto 12),
        WB => WB, M => M,
        EX => EX
        );
    RF : entity work.regfile_64_bit port map(
        clk => clk,
        wr_en => wr_en,
        rs1 => rs1,
        rs2 => rs2,
        rd => WB_rd,
        WB => WB_data,
        rd1 => data_rs1,
        rd2 => data_rs2);
    IMM : entity work.imm_gen port map(
        instruction => instr_in,
        imm_out => imm_out);
end rtl;
