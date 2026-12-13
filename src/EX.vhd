library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity EX is
    port (PC_in, data_rs1, data_rs2, imm_in : in std_logic_vector(63 downto 0);
          funct : in std_logic_vector(3 downto 0); -- funct7 bit 30 & funct3
          rd_in : in std_logic_vector(4 downto 0);
          -- control signals
          WB_in : in std_logic_vector(1 downto 0);
          M_in : in std_logic_vector(3 downto 0);
          EX_in : in std_logic_vector(2 downto 0);
          pc_branch, ALU_result : out std_logic_vector(63 downto 0);
          branch_flag : out std_logic; -- branch condition is true
          write_data : out std_logic_vector(63 downto 0);
          rd_out : out std_logic_vector(4 downto 0);
          WB_out : out std_logic_vector(1 downto 0);
          M_out : out std_logic_vector(3 downto 0));
end EX;
architecture rtl of EX is
    signal ALUSrc, alu_zero : std_logic;
    signal ALUOp : std_logic_vector(1 downto 0);
    signal OP : std_logic_vector(2 downto 0);
    signal mux_out, shifted_imm : std_logic_vector(63 downto 0);
begin
    ALUSrc <= EX_in(2);
    ALUOp <= EX_in(1 downto 0);
    mux_out <= data_rs2 when ALUSrc = '0'
        else imm_in;
    shifted_imm <= imm_in(62 downto 0) & '0';

    pc_branch <= std_logic_vector(unsigned(PC_in) + unsigned(shifted_imm));
    AC : entity work.alu_control port map(
        ALUOp => ALUOp,
        funct => funct,
        OP => OP);

    ALU1 : entity work.alu_64_bit port map(
        data_rs1 => data_rs1,
        data_rs2 => mux_out,
        OP => OP,
        R => ALU_result,
        Zero => alu_zero);
    -- Only a branch can assert branch_flag. BLT compares signed values directly.
    process(M_in,funct,alu_zero,data_rs1,data_rs2)
    begin
        branch_flag <= '0';
        if M_in(2) = '1' then
            case funct(2 downto 0) is
                when "000" =>
                    branch_flag <= alu_zero; -- BEQ

                when "001" =>
                    branch_flag <= not alu_zero; -- BNE

                when "100" =>
                    -- BLT signed
                    if signed(data_rs1) < signed(data_rs2) then
                        branch_flag <= '1';
                    end if;
                when others => null;
            end case;
        end if;
    end process;
    write_data <= data_rs2;
    rd_out <= rd_in;
    WB_out <= WB_in;
    M_out <= M_in;
end rtl;
