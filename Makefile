# Makefile for ILP Processor Simulation
# Targets: compile, simulate, view, clean, all

# Tools
IVERILOG = iverilog
VVP = vvp
GTKWAVE = gtkwave

# Source files
SOURCES = processor.sv \
          register_file.sv \
          alu.sv \
          multiplier.sv \
          instruction_memory.sv \
          testbench.sv

# Output files
VVP_FILE = ilp_processor.vvp
VCD_FILE = ilp_processor.vcd

# Compiler flags
IVERILOG_FLAGS = -g2012 -Wall

# Default target
.PHONY: all
all: compile simulate

# Compile SystemVerilog sources
.PHONY: compile
compile: $(SOURCES)
	@echo "========================================="
	@echo "  Compiling SystemVerilog sources..."
	@echo "========================================="
	$(IVERILOG) $(IVERILOG_FLAGS) -o $(VVP_FILE) $(SOURCES)
	@echo "Compilation successful!"
	@echo ""

# Run simulation
.PHONY: simulate
simulate: $(VVP_FILE)
	@echo "========================================="
	@echo "  Running simulation..."
	@echo "========================================="
	$(VVP) $(VVP_FILE) | tee sim_output.txt
	@echo ""
	@echo "Simulation complete!"
	@echo "VCD file generated: $(VCD_FILE)"
	@echo "Simulation output saved to: sim_output.txt"
	@echo ""

# View waveforms in GTKwave
.PHONY: view
view: $(VCD_FILE)
	@echo "========================================="
	@echo "  Launching GTKwave..."
	@echo "========================================="
	@echo "Opening waveform viewer with $(VCD_FILE)"
	@echo ""
	@echo "Suggested signals to view:"
	@echo "  - testbench.clk"
	@echo "  - testbench.reset"
	@echo "  - testbench.pc"
	@echo "  - testbench.done"
	@echo "  - testbench.dut.scoreboard[*]"
	@echo "  - testbench.dut.register_busy"
	@echo "  - testbench.dut.mul_busy"
	@echo "  - testbench.dut.mul_valid"
	@echo "  - testbench.dut.rf.registers[1..7]"
	@echo ""
	$(GTKWAVE) $(VCD_FILE) &

# Clean generated files
.PHONY: clean
clean:
	@echo "Cleaning generated files..."
	rm -f $(VVP_FILE) $(VCD_FILE)
	@echo "Clean complete!"

# Run everything: compile, simulate, and view
.PHONY: run
run: compile simulate view

# Help target
.PHONY: help
help:
	@echo "========================================="
	@echo "  ILP Processor Makefile"
	@echo "========================================="
	@echo ""
	@echo "Available targets:"
	@echo "  all       - Compile and simulate (default)"
	@echo "  compile   - Compile SystemVerilog sources"
	@echo "  simulate  - Run the simulation"
	@echo "  view      - Open GTKwave to view waveforms"
	@echo "  run       - Compile, simulate, and view"
	@echo "  clean     - Remove generated files"
	@echo "  help      - Show this help message"
	@echo ""
	@echo "Usage examples:"
	@echo "  make              # Compile and simulate"
	@echo "  make run          # Do everything"
	@echo "  make view         # View existing waveforms"
	@echo "  make clean        # Clean up"
	@echo ""
	@echo "Source files:"
	@echo "  $(SOURCES)"
	@echo ""
	@echo "========================================="
