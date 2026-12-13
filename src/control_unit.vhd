library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity control_unit is
    port (opcode : in std_logic_vector(6 downto 0);
          funct3 : in std_logic_vector(2 downto 0);
          WB : out std_logic_vector(1 downto 0);
          M : out std_logic_vector(3 downto 0);
          EX : out std_logic_vector(2 downto 0));
end control_unit;
architecture rtl of control_unit is
begin
    -- WB = RegWrite & MemtoReg
    -- M = WordAccess & Branch & MemRead & MemWrite
    -- EX = ALUSrc & ALUOp
    process(opcode, funct3)
    begin
        WB <= "00"; M <= "0000"; EX <= "000";
        case opcode is
            when "0110011" => -- ADD SUB AND OR XOR
                if funct3 = "000" or funct3 = "111" or
                   funct3 = "110" or funct3 = "100" then
                    WB <= "10"; EX <= "010";
                end if;
            when "0010011" => -- ADDI (including NOP)
                if funct3 = "000" then
                    WB <= "10";
                    EX <= "111";
                end if;

            when "0000011" => -- LD / LW
                if funct3 = "011" then
                    WB <= "11";
                    M <= "0010";
                    EX <= "100";

                elsif funct3 = "010" then
                    WB <= "11";
                    M <= "1010";
                    EX <= "100";
                end if;
            when "0100011" => -- SD / SW
                if funct3 = "011" then
                    M <= "0001";
                    EX <= "100";
                elsif funct3 = "010" then
                    M <= "1001";
                    EX <= "100";
                end if;
            when "1100011" => -- BEQ BNE BLT
                if funct3 = "000" or funct3 = "001" or funct3 = "100" then
                    M <= "0100"; EX <= "001";
                end if;
            when others => null;
        end case;
    end process;
end rtl;
