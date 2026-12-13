library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity instruction_memory is
    port (
        address     : in std_logic_vector(63 downto 0);
        instruction : out std_logic_vector(31 downto 0)
    );
end instruction_memory;

architecture rtl of instruction_memory is

    type rom_type is array (0 to 19)
        of std_logic_vector(31 downto 0);

    constant rom : rom_type := (

        0  => x"00A00093", -- I-Type: addi x1,x0,10 bonus

        1  => x"00000013", -- NOP
        2  => x"00000013", -- NOP
        3  => x"00000013", -- NOP

        4  => x"00108133", -- R-Type: add x2,x1,x1 required

        5  => x"00000013", -- NOP
        6  => x"00000013", -- NOP
        7  => x"00000013", -- NOP

        8  => x"402081B3", -- R-Type: sub x3,x1,x2 required
        9  => x"0020F233", -- R-Type: and x4,x1,x2 required
        10 => x"0020E2B3", -- R-Type: or  x5,x1,x2 required
        11 => x"0020C333", -- R-Type: xor x6,x1,x2 bonus
        12 => x"00108A63", -- SB-Type: beq x1,x1,+20 required
        13 => x"00203023", -- S-Type: sd x2,0(x0) required
        14 => x"00003383", -- I-Type: ld x7,0(x0) required
        15 => x"00302423", -- S-Type: sw x3,8(x0) bonus
        16 => x"00000013", -- NOP
        17 => x"00802403", -- I-Type: lw x8,8(x0) bonus
        18 => x"02209463", -- SB-Type: bne x1,x2,+40 bonus
        19 => x"0211C863"  -- SB-Type: blt x3,x1,+48 bonus

    );

begin

    process(address)
        variable index : integer;
    begin

        instruction <= x"00000013";

        if address(1 downto 0) = "00" and
           shift_right(unsigned(address), 2) <= 19 then

            index := to_integer(
                shift_right(unsigned(address), 2)
            );

            instruction <= rom(index);

        end if;

    end process;

end rtl;
