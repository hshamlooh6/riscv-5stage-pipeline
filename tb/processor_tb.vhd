-- ========================================================================
-- processor_tb.vhd
-- Self-checking testbench for the 5-stage pipelined 64-bit RISC-V processor.
--
-- It runs the program stored in instruction_memory.vhd and checks:
--   * the final value of x1..x8 (full 64 bits)
--   * that no other register is written
--   * the beq branch: PC goes from 60 straight to 68, and the NOP at
--     PC 64 is never fetched
--
-- Register writes are recorded from the debug outputs of the processor.
-- The simulation ends with a failure if any check fails.
-- VHDL-2008.
-- ========================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use std.textio.all;
use std.env.all;

entity processor_tb is
end processor_tb;

architecture sim of processor_tb is

    constant CLK_PERIOD : time    := 10 ns;
    constant RUN_CYCLES : integer := 40;  -- enough for every write to reach WB

    signal clk           : std_logic := '0';
    signal reset         : std_logic := '1';
    signal debug_pc      : std_logic_vector(63 downto 0);
    signal debug_wb_data : std_logic_vector(63 downto 0);
    signal debug_wb_rd   : std_logic_vector(4 downto 0);
    signal debug_wr_en   : std_logic;

    signal sim_done : boolean := false;

    -- Shadow copy of the register file, built from the debug outputs
    type reg_array   is array (0 to 31) of std_logic_vector(63 downto 0);
    type count_array is array (0 to 31) of natural;

    signal shadow_regs  : reg_array   := (others => (others => '0'));
    signal write_count  : count_array := (others => 0);

    -- Branch tracking (beq x1,x1,+20 at PC 48 jumps to 68)
    signal seen_pc_64   : boolean := false;
    signal seen_60_to_68 : boolean := false;
    signal seen_pc_68   : boolean := false;

    -- Expected final values (negatives are sign-extended to 64 bits)
    constant EXPECTED : reg_array := (
        1      => std_logic_vector(to_signed( 10, 64)),
        2      => std_logic_vector(to_signed( 20, 64)),
        3      => std_logic_vector(to_signed(-10, 64)),
        4      => std_logic_vector(to_signed(  0, 64)),
        5      => std_logic_vector(to_signed( 30, 64)),
        6      => std_logic_vector(to_signed( 30, 64)),
        7      => std_logic_vector(to_signed( 20, 64)),
        8      => std_logic_vector(to_signed(-10, 64)),
        others => (others => '0')
    );

    procedure print(msg : string) is
        variable l : line;
    begin
        write(l, msg);
        writeline(output, l);
    end procedure;

begin

    DUT : entity work.processor
        port map (
            clk           => clk,
            reset         => reset,
            debug_pc      => debug_pc,
            debug_wb_data => debug_wb_data,
            debug_wb_rd   => debug_wb_rd,
            debug_wr_en   => debug_wr_en
        );

    -- 10 ns clock
    clk <= not clk after CLK_PERIOD / 2 when not sim_done else '0';

    -- Record every register write. The register file writes on the rising
    -- edge, so the debug outputs are sampled on the same edge.
    MONITOR_WRITES : process(clk)
        variable rd : integer;
    begin
        if rising_edge(clk) and reset = '0' then
            if debug_wr_en = '1' then
                rd := to_integer(unsigned(debug_wb_rd));
                shadow_regs(rd) <= debug_wb_data;
                write_count(rd) <= write_count(rd) + 1;
                print("  write x" & integer'image(rd) & " = " &
                      integer'image(to_integer(signed(debug_wb_data(31 downto 0)))) &
                      "  (0x" & to_hstring(debug_wb_data) & ")");
            end if;
        end if;
    end process;

    -- Track the PC to check the beq branch
    MONITOR_PC : process(clk)
        variable prev_pc : integer := -1;
        variable pc      : integer;
    begin
        if rising_edge(clk) and reset = '0' then
            pc := to_integer(unsigned(debug_pc(31 downto 0)));
            if pc = 64 then
                seen_pc_64 <= true;
            end if;
            if pc = 68 then
                seen_pc_68 <= true;
                if prev_pc = 60 then
                    seen_60_to_68 <= true;
                end if;
            end if;
            prev_pc := pc;
        end if;
    end process;

    STIMULUS : process
        variable passed : natural := 0;
        variable failed : natural := 0;

        procedure check(ok : boolean; name : string) is
        begin
            if ok then
                passed := passed + 1;
                print("PASS: " & name);
            else
                failed := failed + 1;
                print("FAIL: " & name);
            end if;
        end procedure;

        variable others_written : boolean;
    begin
        -- Short reset pulse (2 clock cycles)
        reset <= '1';
        wait for 2 * CLK_PERIOD;
        wait until falling_edge(clk);
        reset <= '0';

        print("Running program from instruction_memory.vhd ...");
        for i in 1 to RUN_CYCLES loop
            wait until rising_edge(clk);
        end loop;
        wait for 1 ns;  -- let the last recorded write settle

        print("");
        print("---- Register checks ----");
        for r in 1 to 8 loop
            check(shadow_regs(r) = EXPECTED(r) and write_count(r) = 1,
                  "x" & integer'image(r) & " = " &
                  integer'image(to_integer(signed(EXPECTED(r)(31 downto 0)))) &
                  " (got 0x" & to_hstring(shadow_regs(r)) &
                  ", written " & integer'image(write_count(r)) & " time(s))");
        end loop;

        others_written := false;
        for r in 9 to 31 loop
            if write_count(r) /= 0 then
                others_written := true;
            end if;
        end loop;
        check(not others_written and write_count(0) = 0,
              "no writes to x0 or x9..x31");

        print("");
        print("---- Branch checks ----");
        check(seen_60_to_68, "beq taken: PC goes from 60 to 68");
        check(seen_pc_68,    "PC reaches the beq target 68");
        check(not seen_pc_64, "NOP at PC 64 is skipped");

        print("");
        print("---- Summary ----");
        print(integer'image(passed) & " passed, " & integer'image(failed) & " failed");

        sim_done <= true;
        if failed = 0 then
            print("RESULT: PASS");
            finish;
        else
            print("RESULT: FAIL");
            assert false report "processor_tb: " & integer'image(failed) &
                " check(s) failed" severity failure;
        end if;
        wait;
    end process;

end sim;
