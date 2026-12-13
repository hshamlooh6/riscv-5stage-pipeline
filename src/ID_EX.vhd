library ieee;
use ieee.std_logic_1164.all;

-- ID_EX pipeline register: 274 bits.
entity ID_EX is
    port (
        clk   : in std_logic;
        reset : in std_logic;
        PC_in               : in  std_logic_vector(63 downto 0);
        data_rs1_in         : in  std_logic_vector(63 downto 0);
        data_rs2_in         : in  std_logic_vector(63 downto 0);
        imm_in              : in  std_logic_vector(63 downto 0);
        rd_in               : in  std_logic_vector(4 downto 0);
        funct_in            : in  std_logic_vector(3 downto 0);
        WB_in               : in  std_logic_vector(1 downto 0);
        M_in                : in  std_logic_vector(3 downto 0);
        EX_in               : in  std_logic_vector(2 downto 0);
        PC_out              : out std_logic_vector(63 downto 0);
        data_rs1_out        : out std_logic_vector(63 downto 0);
        data_rs2_out        : out std_logic_vector(63 downto 0);
        imm_out             : out std_logic_vector(63 downto 0);
        rd_out              : out std_logic_vector(4 downto 0);
        funct_out           : out std_logic_vector(3 downto 0);
        WB_out              : out std_logic_vector(1 downto 0);
        M_out               : out std_logic_vector(3 downto 0);
        EX_out              : out std_logic_vector(2 downto 0)
    );
end ID_EX;
architecture rtl of ID_EX is

    signal PC_reg       : std_logic_vector(63 downto 0);
    signal data_rs1_reg : std_logic_vector(63 downto 0);
    signal data_rs2_reg : std_logic_vector(63 downto 0);
    signal imm_reg      : std_logic_vector(63 downto 0);
    signal rd_reg       : std_logic_vector(4 downto 0);
    signal funct_reg    : std_logic_vector(3 downto 0);
    signal WB_reg       : std_logic_vector(1 downto 0);
    signal M_reg        : std_logic_vector(3 downto 0);
    signal EX_reg       : std_logic_vector(2 downto 0);

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then

                PC_reg       <= (others => '0');
                data_rs1_reg <= (others => '0');
                data_rs2_reg <= (others => '0');
                imm_reg      <= (others => '0');
                rd_reg       <= (others => '0');
                funct_reg    <= (others => '0');
                WB_reg       <= (others => '0');
                M_reg        <= (others => '0');
                EX_reg       <= (others => '0');

            else

                PC_reg       <= PC_in;
                data_rs1_reg <= data_rs1_in;
                data_rs2_reg <= data_rs2_in;
                imm_reg      <= imm_in;
                rd_reg       <= rd_in;
                funct_reg    <= funct_in;
                WB_reg       <= WB_in;
                M_reg        <= M_in;
                EX_reg       <= EX_in;

            end if;
        end if;
    end process;

    -- Connect internal signals to output ports

    PC_out       <= PC_reg;
    data_rs1_out <= data_rs1_reg;
    data_rs2_out <= data_rs2_reg;
    imm_out      <= imm_reg;
    rd_out       <= rd_reg;
    funct_out    <= funct_reg;
    WB_out       <= WB_reg;
    M_out        <= M_reg;
    EX_out       <= EX_reg;

end rtl;
