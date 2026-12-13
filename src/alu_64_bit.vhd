library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_64_bit is
    port (data_rs1, data_rs2 : in std_logic_vector(63 downto 0);
          OP : in std_logic_vector(2 downto 0);
          R : out std_logic_vector(63 downto 0);
          Zero : out std_logic);
end alu_64_bit;
architecture rtl of alu_64_bit is
    signal alu_result : std_logic_vector(63 downto 0);
begin
    process(data_rs1,data_rs2,OP)
    begin
        case OP is
            when "000" =>
                alu_result <= (others => '0');

            when "001" =>
                alu_result <= std_logic_vector(unsigned(data_rs1) - unsigned(data_rs2));

            when "010" =>
                alu_result <= std_logic_vector(unsigned(data_rs1) + unsigned(data_rs2));

            when "011" =>
                alu_result <= data_rs1 and data_rs2;

            when "100" =>
                alu_result <= data_rs1 or data_rs2;

            when "101" =>
                alu_result <= data_rs1 xor data_rs2;

            when "110" =>
                alu_result <= not data_rs1;

            when "111" =>
                alu_result <= (others => '1');

            when others =>
                alu_result <= (others => 'Z');
        end case;
    end process;
    R <= alu_result;
    Zero <= '1' when alu_result = x"0000000000000000" else '0';
end rtl;
