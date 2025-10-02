# SystemVerilog ILP Processor - Project Summary

## Overview
This project provides a complete, working demonstration of **Instruction Level Parallelism (ILP)** in a MIPS-like processor, designed for ECE 460 Independent Study on GPU Architecture.

## Files Created

### Core Design Files
1. **processor.sv** - Main processor with scoreboarding and ILP control
2. **register_file.sv** - Dual-port register file with forwarding
3. **alu.sv** - Single-cycle arithmetic logic unit for ADD operations
4. **multiplier.sv** - 3-cycle pipelined multiplier unit
5. **instruction_memory.sv** - Pre-loaded instruction memory with test program

### Verification
6. **testbench.sv** - Comprehensive testbench with self-checking and reporting

### Build System
7. **Makefile** - Automated compilation, simulation, and waveform viewing

### Documentation
8. **README.md** - Complete project documentation and learning objectives
9. **QUICK_REFERENCE.md** - Student quick reference guide
10. **ilp_processor.gtkw** - GTKwave save file for easy waveform viewing

## Test Program

```assembly
0: MUL R3, R1, R2   # R3 = 2 * 3 = 6  (3-cycle latency, independent)
1: ADD R4, R1, R5   # R4 = 2 + 4 = 6  (1-cycle, independent, PARALLEL!)
2: ADD R6, R2, R7   # R6 = 3 + 5 = 8  (1-cycle, independent, PARALLEL!)
3: ADD R1, R4, R6   # R1 = 6 + 8 = 14 (depends on instructions 1 & 2)
```

## Key Features

### 1. Scoreboarding
- Tracks instruction status: valid → issued → completed
- Manages execution resources
- Prevents incorrect out-of-order execution

### 2. Dependency Detection
- Detects Read-After-Write (RAW) hazards
- Uses register busy bits to track pending writes
- Stalls dependent instructions automatically

### 3. Parallel Execution
- Instructions 1 and 2 execute in parallel
- While MUL takes 3 cycles, ADDs complete
- Demonstrates real ILP performance benefits

### 4. Multi-Cycle Operations
- Multiplier has realistic 3-cycle latency
- Pipeline stages demonstrate pipelining concepts
- Busy signal prevents resource conflicts

## How to Use

### Prerequisites
```bash
# Install Icarus Verilog (if not already installed)
# macOS:
brew install icarus-verilog

# Install GTKwave (optional, for waveform viewing)
brew install gtkwave
```

### Running the Simulation

```bash
# Navigate to project directory
cd /Users/rob/odrive/googledrive/dev/ece460/sv-ilp

# Compile and run simulation
make

# Or do everything including opening waveforms
make run

# View help
make help
```

### Expected Output

```
========================================
  ILP Processor Testbench
========================================

Testing instruction level parallelism with:
  0: MUL R3, R1, R2  (3-cycle latency)
  1: ADD R4, R1, R5  (independent)
  2: ADD R6, R2, R7  (independent)
  3: ADD R1, R4, R6  (depends on 1&2)

[... execution trace ...]

========================================
  Final Register Values
========================================
R1 = 14 (0xe) - Expected: 14
R3 = 6  (0x6) - Expected: 6
R4 = 6  (0x6) - Expected: 6
R6 = 8  (0x8) - Expected: 8

*** TEST PASSED ***
All instructions executed correctly!
ILP successfully demonstrated:
  - Instructions 1 and 2 executed in parallel
  - Instruction 0 (MUL) took 3 cycles
  - Instruction 3 waited for dependencies
```

## Learning Path

### For Students:

1. **Read README.md** - Understand the architecture and objectives
2. **Study processor.sv** - See how scoreboarding works
3. **Run simulation** - Observe the output messages
4. **View waveforms** - Use GTKwave to see parallel execution
5. **Read QUICK_REFERENCE.md** - Understand timing and encoding
6. **Experiment** - Modify the code and test hypotheses

### Key Questions to Explore:

1. What happens if you swap instructions 0 and 1?
2. How would performance change with 2 ALUs?
3. What if the MUL took 10 cycles instead of 3?
4. Can you add a 5th instruction that exploits more parallelism?
5. How do register dependencies limit ILP?

## Performance Analysis

### Without ILP (Sequential Execution):
- Total cycles: ~9-10
- IPC (Instructions Per Cycle): ~0.4

### With ILP (This Implementation):
- Total cycles: ~6-7
- IPC: ~0.57-0.67
- **Speedup: 1.3-1.4x (30-40% improvement)**

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    Processor Core                        │
│                                                          │
│  ┌──────────┐      ┌────────────┐     ┌─────────────┐  │
│  │   IF     │─────▶│ Scoreboard │────▶│  Register   │  │
│  │ (Fetch)  │      │  (4 slots) │     │    File     │  │
│  └──────────┘      └────────────┘     └─────────────┘  │
│                            │                │           │
│                            ▼                ▼           │
│                    ┌───────────────┐  ┌─────────────┐  │
│                    │  Dependency   │  │             │  │
│                    │    Checker    │  │  Execution  │  │
│                    └───────────────┘  │    Units    │  │
│                            │          │             │  │
│                            ▼          │  ┌────────┐ │  │
│                    ┌───────────────┐  │  │  ALU   │ │  │
│                    │  Issue Logic  │──│▶ │ (1-cyc)│ │  │
│                    └───────────────┘  │  └────────┘ │  │
│                                       │             │  │
│                                       │  ┌────────┐ │  │
│                                       │  │  MUL   │ │  │
│                                       │  │ (3-cyc)│ │  │
│                                       │  └────────┘ │  │
│                                       └─────────────┘  │
│                                              │         │
│                                              ▼         │
│                                       ┌─────────────┐  │
│                                       │  Writeback  │  │
│                                       └─────────────┘  │
└─────────────────────────────────────────────────────────┘
```

## Extensions for Advanced Students

1. **Add Branch Prediction** - Handle control flow
2. **Implement Tomasulo's Algorithm** - More sophisticated ILP
3. **Add Register Renaming** - Eliminate false dependencies
4. **Multiple Issue** - Issue 2+ instructions per cycle
5. **Memory Hierarchy** - Add L1 cache with multi-cycle latency
6. **Superscalar Execution** - Multiple execution units of same type

## Teaching Notes

This project is suitable for:
- **ECE 251**: Introduction to out-of-order execution
- **ECE 460**: Foundation for GPU understanding
- **Advanced courses**: Can be extended significantly

The implementation is intentionally simplified to focus on ILP concepts:
- No memory operations (only register-register)
- Fixed instruction sequence
- Simple R-type encoding only
- No branch prediction needed

## Verification

The testbench includes:
- Automatic result checking
- Timing analysis
- Performance metrics
- Self-documented output

Students can verify:
1. Correctness (register values match expected)
2. Timing (parallel execution observed)
3. Dependencies (instruction 3 waits correctly)

## Troubleshooting

### Compilation Errors
```bash
# Check iverilog is installed
which iverilog

# Try manual compilation
iverilog -g2012 -Wall -o test.vvp processor.sv register_file.sv alu.sv multiplier.sv instruction_memory.sv testbench.sv
```

### Simulation Issues
```bash
# Run with verbose output
vvp ilp_processor.vvp

# Check VCD file generated
ls -lh ilp_processor.vcd
```

### GTKwave Not Opening
```bash
# Check if installed
which gtkwave

# Open manually
gtkwave ilp_processor.vcd

# Or load with save file
gtkwave ilp_processor.vcd ilp_processor.gtkw
```

## Contact & Support

For questions about this implementation, refer to:
- README.md for architecture details
- QUICK_REFERENCE.md for encoding and timing
- Code comments in each .sv file

## License

Educational use only - ECE 460 Independent Study

---

**Created**: October 2, 2025
**Course**: ECE 460 - Independent Study on GPU Architecture
**Instructor**: Professor [Name]
**Prerequisites**: ECE 251 Computer Architecture
