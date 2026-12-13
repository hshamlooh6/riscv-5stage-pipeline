library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity imm_gen is
    port (instruction : in std_logic_vector(31 downto 0);
          imm_out : out std_logic_vector(63 downto 0));
end imm_gen;
architecture rtl of imm_gen is
begin
    process(instruction)
    begin
        case instruction(6 downto 0) is -- opcode
            when "0000011" | "0010011" =>
                -- I-type
                imm_out <= std_logic_vector(resize(signed(instruction(31 downto 20)),64));
            when "0100011" =>
                -- S-type
                imm_out <= std_logic_vector(resize(signed(instruction(31 downto 25) & instruction(11 downto 7)),64));
            when "1100011" =>
                -- SB-type (bit 0 is appended in EX)
                imm_out <= std_logic_vector(resize(signed(instruction(31) & instruction(7) & instruction(30 downto 25) & instruction(11 downto 8)),64));
            when others => imm_out <= (others => '0');
        end case;
    end process;
end rtl;
