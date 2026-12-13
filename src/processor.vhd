library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity processor is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic := '0';
        debug_pc      : out std_logic_vector(63 downto 0);
        debug_wb_data : out std_logic_vector(63 downto 0);
        debug_wb_rd   : out std_logic_vector(4 downto 0);
        debug_wr_en   : out std_logic
    );
end processor;

architecture rtl of processor is

    -- IF stage
    signal pc_current : std_logic_vector(63 downto 0);
    signal if_instr : std_logic_vector(31 downto 0);
    signal pcsrc : std_logic;
    signal pc_branch : std_logic_vector(63 downto 0);

    -- IF/ID outputs
    signal ifid_pc : std_logic_vector(63 downto 0);
    signal ifid_instr : std_logic_vector(31 downto 0);

    -- ID outputs
    signal id_pc, id_data_rs1, id_data_rs2, id_imm : std_logic_vector(63 downto 0);
    signal id_rd : std_logic_vector(4 downto 0);
    signal id_funct : std_logic_vector(3 downto 0);
    signal id_wb : std_logic_vector(1 downto 0);
    signal id_m : std_logic_vector(3 downto 0);
    signal id_ex : std_logic_vector(2 downto 0);

    -- ID/EX outputs
    signal idex_pc, idex_data_rs1, idex_data_rs2, idex_imm : std_logic_vector(63 downto 0);
    signal idex_rd : std_logic_vector(4 downto 0);
    signal idex_funct : std_logic_vector(3 downto 0);
    signal idex_wb : std_logic_vector(1 downto 0);
    signal idex_m : std_logic_vector(3 downto 0);
    signal idex_ex : std_logic_vector(2 downto 0);

    -- EX outputs
    signal ex_pc_branch, ex_alu_result, ex_write : std_logic_vector(63 downto 0);
    signal ex_branch_flag : std_logic;
    signal ex_rd : std_logic_vector(4 downto 0);
    signal ex_wb : std_logic_vector(1 downto 0);
    signal ex_m : std_logic_vector(3 downto 0);

    -- EX/MEM outputs
    signal exmem_pc_branch, exmem_alu_result, exmem_write : std_logic_vector(63 downto 0);
    signal exmem_branch_flag : std_logic;
    signal exmem_rd : std_logic_vector(4 downto 0);
    signal exmem_wb : std_logic_vector(1 downto 0);
    signal exmem_m, mem_control : std_logic_vector(3 downto 0);

    -- MEM outputs
    signal mem_read, mem_alu_result : std_logic_vector(63 downto 0);
    signal mem_rd : std_logic_vector(4 downto 0);
    signal mem_wb : std_logic_vector(1 downto 0);

    -- MEM/WB outputs
    signal memwb_read, memwb_alu_result : std_logic_vector(63 downto 0);
    signal memwb_rd : std_logic_vector(4 downto 0);
    signal memwb_wb : std_logic_vector(1 downto 0);

    -- WB feedback to ID
    signal wb_enable, wb_enable_safe : std_logic;
    signal wb_rd : integer range 0 to 31;
    signal wb_data : std_logic_vector(63 downto 0);

begin
    -- IF stage
    FETCH_STAGE : entity work.IF_stage
        port map (clk => clk, reset => reset, PCSrc => pcsrc,
                  pc_branch => pc_branch, PC_out => pc_current,
                  instr_out => if_instr);

    -- IF/ID pipeline register
    IFID : entity work.IF_ID
        port map (
            clk       => clk,
            reset     => reset,
            PC_in     => pc_current,
            instr_in  => if_instr,
            PC_out    => ifid_pc,
            instr_out => ifid_instr
        );

    -- ID stage
    -- Prevent pending writes while reset is asserted.
    wb_enable_safe <= wb_enable when reset = '0' else '0';

    DECODE_STAGE : entity work.ID
        port map (
            clk      => clk,
            PC_in    => ifid_pc,
            instr_in => ifid_instr,
            wr_en    => wb_enable_safe,
            WB_rd    => wb_rd,
            WB_data  => wb_data,
            PC_out   => id_pc,
            data_rs1 => id_data_rs1,
            data_rs2 => id_data_rs2,
            imm_out  => id_imm,
            rd       => id_rd,
            funct    => id_funct,
            WB       => id_wb,
            M        => id_m,
            EX       => id_ex
        );

    -- ID/EX pipeline register (274 bits)
    IDEX : entity work.ID_EX
        port map (
            clk          => clk,
            reset        => reset,
            PC_in        => id_pc,
            data_rs1_in  => id_data_rs1,
            data_rs2_in  => id_data_rs2,
            imm_in       => id_imm,
            rd_in        => id_rd,
            funct_in     => id_funct,
            WB_in        => id_wb,
            M_in         => id_m,
            EX_in        => id_ex,
            PC_out       => idex_pc,
            data_rs1_out => idex_data_rs1,
            data_rs2_out => idex_data_rs2,
            imm_out      => idex_imm,
            rd_out       => idex_rd,
            funct_out    => idex_funct,
            WB_out       => idex_wb,
            M_out        => idex_m,
            EX_out       => idex_ex
        );

    -- EX stage
    EXECUTE_STAGE : entity work.EX
        port map (
            PC_in       => idex_pc,
            data_rs1    => idex_data_rs1,
            data_rs2    => idex_data_rs2,
            imm_in      => idex_imm,
            funct       => idex_funct,
            rd_in       => idex_rd,
            WB_in       => idex_wb,
            M_in        => idex_m,
            EX_in       => idex_ex,
            pc_branch   => ex_pc_branch,
            ALU_result  => ex_alu_result,
            branch_flag => ex_branch_flag,
            write_data  => ex_write,
            rd_out      => ex_rd,
            WB_out      => ex_wb,
            M_out       => ex_m
        );

    -- EX/MEM pipeline register (204 bits)
    EXMEM : entity work.EX_MEM
        port map (
            clk             => clk,
            reset           => reset,
            pc_branch_in    => ex_pc_branch,
            ALU_result_in   => ex_alu_result,
            write_data_in   => ex_write,
            branch_flag_in  => ex_branch_flag,
            rd_in           => ex_rd,
            WB_in           => ex_wb,
            M_in            => ex_m,
            pc_branch_out   => exmem_pc_branch,
            ALU_result_out  => exmem_alu_result,
            write_data_out  => exmem_write,
            branch_flag_out => exmem_branch_flag,
            rd_out          => exmem_rd,
            WB_out          => exmem_wb,
            M_out           => exmem_m
        );

    -- MEM stage
    mem_control <= exmem_m when reset = '0' else "0000";

    MEMORY_STAGE : entity work.MEM
        port map (
            clk            => clk,
            pc_branch_in   => exmem_pc_branch,
            ALU_result_in  => exmem_alu_result,
            branch_flag    => exmem_branch_flag,
            write_data     => exmem_write,
            rd_in          => exmem_rd,
            WB_in          => exmem_wb,
            M_in           => mem_control,
            PCSrc          => pcsrc,
            pc_branch_out  => pc_branch,
            read_data      => mem_read,
            ALU_result_out => mem_alu_result,
            rd_out         => mem_rd,
            WB_out         => mem_wb
        );

    -- MEM/WB pipeline register
    MEMWB : entity work.MEM_WB
        port map (
            clk            => clk,
            reset          => reset,
            read_data_in   => mem_read,
            ALU_result_in  => mem_alu_result,
            rd_in          => mem_rd,
            WB_in          => mem_wb,
            read_data_out  => memwb_read,
            ALU_result_out => memwb_alu_result,
            rd_out         => memwb_rd,
            WB_out         => memwb_wb
        );

    -- WB stage: feedback to the Register File in ID
    WRITEBACK_STAGE : entity work.WB
        port map (
            read_data  => memwb_read,
            ALU_result => memwb_alu_result,
            rd_in      => memwb_rd,
            WB_in      => memwb_wb,
            wr_en      => wb_enable,
            WB_rd      => wb_rd,
            WB_data    => wb_data
        );

    -- Debug outputs for RTL simulation / observation
    debug_pc      <= pc_current;
    debug_wb_data <= wb_data;
    debug_wb_rd   <= memwb_rd;
    debug_wr_en   <= wb_enable_safe when memwb_rd /= "00000" else '0';

end rtl;
