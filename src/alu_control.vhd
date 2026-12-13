library ieee;
use ieee.std_logic_1164.all;

entity alu_control is
    port (
        ALUOp : in std_logic_vector(1 downto 0);
        funct : in std_logic_vector(3 downto 0);

        OP    : out std_logic_vector(2 downto 0)
    );
end alu_control;

architecture rtl of alu_control is
begin

    process(ALUOp, funct)
    begin

        OP <= "000";

        case ALUOp is

            -- LOAD and STORE
            when "00" =>
                OP <= "010"; -- ADD

            -- Branch
            when "01" =>
                OP <= "001"; -- SUB

            -- R-Type
            when "10" =>

                case funct is -- 1 bit from funct7 and 3 bits from funct3

                    when "0000" =>
                        OP <= "010"; -- ADD

                    when "1000" =>
                        OP <= "001"; -- SUB

                    when "0111" =>
                        OP <= "011"; -- AND

                    when "0110" =>
                        OP <= "100"; -- OR

                    when "0100" =>
                        OP <= "101"; -- XOR

                    when others =>
                        OP <= "000";

                end case;

            -- I-Type Arithmetic
            -- control_unit only accepts ADDI (funct3 = "000"), so ANDI, ORI
            -- and XORI are not decoded here.
            when "11" =>

                case funct(2 downto 0) is

                    when "000" =>
                        OP <= "010"; -- ADDI

                    when others =>
                        OP <= "000";

                end case;

            when others =>
                OP <= "000";

        end case;

    end process;

end rtl;
