# Instruction Level Parallelism (ILP) Processor in SystemVerilog

## Overview

This project demonstrates **Instruction Level Parallelism (ILP)** using a simplified MIPS-like processor implemented in SystemVerilog. The processor can execute independent instructions in parallel while respecting data dependencies.

## Educational Objectives

Students will learn:
1. **Data Dependency Detection** - RAW (Read-After-Write) hazards
2. **Out-of-Order Execution** - Instructions execute when ready, not in program order
3. **Scoreboarding** - Tracking instruction status and register availability
4. **Pipeline Stalls** - How long-latency operations affect throughput
5. **Performance Benefits** - Quantifying ILP speedup

## Test Program

The processor executes this 4-instruction program:

```assembly
0: MUL R3, R1, R2   # R3 = R1 * R2 = 2 * 3 = 6  (3-cycle latency)
1: ADD R4, R1, R5   # R4 = R1 + R5 = 2 + 4 = 6  (1-cycle, independent)
2: ADD R6, R2, R7   # R6 = R2 + R7 = 3 + 5 = 8  (1-cycle, independent)
3: ADD R1, R4, R6   # R1 = R4 + R6 = 6 + 8 = 14 (depends on 1 & 2)
```

### Initial Register Values
- R1 = 2
- R2 = 3
- R5 = 4
- R7 = 5

### Expected Results
- R3 = 6  (from MUL)
- R4 = 6  (from ADD #1)
- R6 = 8  (from ADD #2)
- R1 = 14 (from ADD #3)

## Key ILP Concepts Demonstrated

### 1. Independent Instructions Execute in Parallel
Instructions 1 and 2 (ADD operations) can execute in parallel because:
- They don't depend on each other
- They don't depend on the MUL instruction (instruction 0)
- They use different source and destination registers

### 2. Dependency Handling
Instruction 3 depends on instructions 1 and 2:
- Must wait for R4 (from instruction 1)
- Must wait for R6 (from instruction 2)
- The scoreboard prevents execution until dependencies are resolved

### 3. Multi-Cycle Operations
The MUL instruction takes 3 cycles:
- While MUL is executing, ADD instructions can complete
- This overlap improves overall throughput

### 4. Performance Improvement
- **Without ILP**: ~9 cycles (sequential execution with stalls)
- **With ILP**: ~6-7 cycles (parallel execution)
- **Speedup**: ~30-40% improvement

## Architecture Components

### 1. **processor.sv** - Main Processor
- Implements scoreboarding for tracking instruction status
- Manages instruction fetch and decode
- Controls execution unit dispatch
- Handles register writeback

### 2. **register_file.sv** - Dual-Port Register File
- 32 general-purpose registers
- Simultaneous read and write capability
- Data forwarding to avoid read-after-write hazards

### 3. **alu.sv** - Arithmetic Logic Unit
- Single-cycle ADD operations
- Combinational logic (immediate results)

### 4. **multiplier.sv** - Pipelined Multiplier
- 3-cycle latency multiplication
- Demonstrates long-latency operations
- Busy signal prevents resource conflicts

### 5. **instruction_memory.sv** - Instruction Memory
- Pre-loaded with test program
- R-type instruction encoding

### 6. **testbench.sv** - Verification Testbench
- Runs simulation
- Verifies correctness
- Reports timing statistics

## Building and Running

### Prerequisites
- Icarus Verilog (iverilog)
- GTKwave (for waveform viewing)

### Quick Start

```bash
# Compile and simulate
make

# Compile, simulate, and open waveforms
make run

# View existing waveforms
make view

# Clean generated files
make clean

# Show help
make help
```

### Manual Commands

```bash
# Compile
iverilog -g2012 -Wall -o ilp_processor.vvp *.sv

# Simulate
vvp ilp_processor.vvp

# View waveforms
gtkwave ilp_processor.vcd
```

## Viewing Waveforms in GTKwave

### Important Signals to Observe:

1. **Control Signals**
   - `testbench.clk` - System clock
   - `testbench.reset` - Reset signal
   - `testbench.pc` - Program counter
   - `testbench.done` - Completion flag

2. **Scoreboard** (shows instruction status)
   - `testbench.dut.scoreboard[0].valid` - Instruction valid
   - `testbench.dut.scoreboard[0].issued` - Instruction issued
   - `testbench.dut.scoreboard[0].completed` - Instruction completed

3. **Dependency Tracking**
   - `testbench.dut.register_busy` - Which registers are busy

4. **Execution Units**
   - `testbench.dut.mul_busy` - Multiplier busy
   - `testbench.dut.mul_valid` - Multiplier result valid
   - `testbench.dut.alu_valid` - ALU result valid

5. **Register File** (observe values changing)
   - `testbench.dut.rf.registers[1]` through `registers[7]`

## Understanding the Output

The simulation produces detailed console output:

```
========================================
  ILP Processor Testbench
========================================

Testing instruction level parallelism...
[Shows timing of instruction fetch, issue, execution, and completion]

========================================
  Final Register Values
========================================
[Shows all register values and comparison with expected]

*** TEST PASSED ***
[Timing analysis and ILP benefits]
```

## Discussion Questions for Students

1. **Why can instructions 1 and 2 execute in parallel?**
   - No data dependencies between them
   - Different source and destination registers

2. **Why must instruction 3 wait?**
   - RAW dependency on R4 (from instruction 1)
   - RAW dependency on R6 (from instruction 2)

3. **What happens during the MUL instruction's 3-cycle latency?**
   - Other independent instructions can execute
   - Demonstrates ILP benefits

4. **How does the scoreboard prevent incorrect execution?**
   - Tracks which registers are being written
   - Prevents reads of registers with pending writes

5. **How would performance change with more execution units?**
   - More parallel execution possible
   - Diminishing returns due to dependencies

## Extensions for Further Learning

1. **Add more execution units** - Multiple ALUs for more parallelism
2. **Implement register renaming** - Eliminate false dependencies
3. **Add branch prediction** - Handle control flow
4. **Implement Tomasulo's algorithm** - More advanced ILP
5. **Add memory operations** - Load/store with caching

## References

- Hennessy & Patterson, "Computer Architecture: A Quantitative Approach"
- Harris & Harris, "Digital Design and Computer Architecture"
- MIPS Instruction Set Architecture documentation

## Author

ECE 460 Independent Study - GPU Architecture
Based on ECE 251 Computer Architecture concepts

---

**License**: Educational use only
