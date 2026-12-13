# Build and run the processor testbench with GHDL (VHDL-2008).
#
#   make        compile and run the testbench (same as `make sim`)
#   make sim    compile and run the testbench
#   make clean  remove build files

GHDL      ?= ghdl
STD       := --std=08
WORKDIR   := build
GHDLFLAGS := $(STD) --workdir=$(WORKDIR)
TOP       := processor_tb

# Ignore NUMERIC_STD metavalue warnings at time 0 (before reset)
RUNFLAGS  := --ieee-asserts=disable-at-0

# Source files in dependency order
SRC := \
	src/alu_64_bit.vhd \
	src/alu_control.vhd \
	src/control_unit.vhd \
	src/imm_gen.vhd \
	src/regfile_64_bit.vhd \
	src/instruction_memory.vhd \
	src/data_memory.vhd \
	src/IF_stage.vhd \
	src/IF_ID.vhd \
	src/ID.vhd \
	src/ID_EX.vhd \
	src/EX.vhd \
	src/EX_MEM.vhd \
	src/MEM.vhd \
	src/MEM_WB.vhd \
	src/WB.vhd \
	src/processor.vhd

TB := tb/processor_tb.vhd

.PHONY: all sim compile clean

all: sim

compile:
	mkdir -p $(WORKDIR)
	$(GHDL) -a $(GHDLFLAGS) $(SRC) $(TB)
	$(GHDL) -e $(GHDLFLAGS) $(TOP)

sim: compile
	$(GHDL) -r $(GHDLFLAGS) $(TOP) $(RUNFLAGS)

clean:
	rm -rf $(WORKDIR) $(TOP) *.o *.cf
