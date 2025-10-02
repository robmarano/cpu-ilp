# ILP Processor Project - Documentation Index

## Quick Navigation

### 🚀 Getting Started
1. **[README.md](README.md)** - Start here! Complete project overview
2. **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - High-level summary
3. **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Quick reference guide
4. **[REVISION_SUMMARY.md](REVISION_SUMMARY.md)** - Implementation details and changes

### 📚 Learning Materials
5. **[EXECUTION_TIMELINE.md](EXECUTION_TIMELINE.md)** - Visual execution timeline
6. **[LAB_WORKSHEET.md](LAB_WORKSHEET.md)** - Hands-on lab exercises

### 💻 Source Code Files
7. **processor.sv** - Main processor with ILP control
8. **register_file.sv** - Dual-port register file
9. **alu.sv** - Single-cycle ALU
10. **multiplier.sv** - 3-cycle multiplier
11. **instruction_memory.sv** - Pre-loaded test program
12. **testbench.sv** - Verification testbench

### 🛠️ Build & Run
13. **Makefile** - Build automation
14. **ilp_processor.gtkw** - GTKwave waveform layout

---

## Document Descriptions

### README.md
**Purpose:** Complete project documentation  
**Audience:** Students and instructors  
**Contents:**
- Architecture overview
- Educational objectives
- Test program explanation
- ILP concepts
- Performance analysis
- Building instructions

**Read this:** Before starting the project

---

### PROJECT_SUMMARY.md
**Purpose:** Executive summary of the project  
**Audience:** Quick overview for instructors  
**Contents:**
- File listing
- Key features
- Expected output
- Learning path
- Troubleshooting

**Read this:** For a quick project overview

---

### QUICK_REFERENCE.md
**Purpose:** Student reference during lab work  
**Audience:** Students during hands-on work  
**Contents:**
- Instruction encoding
- Program breakdown
- Debug signals
- Common pitfalls
- GTKwave tips

**Read this:** While working on experiments

---

### EXECUTION_TIMELINE.md
**Purpose:** Visual understanding of ILP  
**Audience:** Students learning timing concepts  
**Contents:**
- Sequential vs. parallel timelines
- Dependency graphs
- Scoreboard state transitions
- Register busy bit timeline
- Data flow diagrams

**Read this:** To understand timing behavior

---

### REVISION_SUMMARY.md
**Purpose:** Implementation details and design rationale  
**Audience:** Advanced students and developers  
**Contents:**
- Two-cycle operand read explanation
- State machine details
- Cycle-by-cycle execution flow
- Test results
- Common pitfalls avoided
- Icarus Verilog compatibility notes

**Read this:** To understand implementation choices and timing

---

### LAB_WORKSHEET.md
**Purpose:** Structured lab exercises  
**Audience:** Students (graded assignment)  
**Contents:**
- Guided questions
- Experiments to perform
- Performance analysis
- Design questions
- Extension challenges

**Use this:** As a graded lab assignment

---

## Recommended Reading Order

### For Students (First Time)
```
1. README.md (overview)
   ↓
2. QUICK_REFERENCE.md (encoding & basics)
   ↓
3. Run: make
   ↓
4. EXECUTION_TIMELINE.md (understand timing)
   ↓
5. LAB_WORKSHEET.md (hands-on exercises)
```

### For Instructors
```
1. PROJECT_SUMMARY.md (quick overview)
   ↓
2. README.md (detailed documentation)
   ↓
3. LAB_WORKSHEET.md (assessment tool)
   ↓
4. Source code review
```

### For Quick Debugging
```
1. QUICK_REFERENCE.md (signals to check)
   ↓
2. View waveforms: make view
   ↓
3. Check against EXECUTION_TIMELINE.md
```

---

## Source Code Overview

### processor.sv (Main Module)
```
Lines of code: ~240
Key components:
- Scoreboard (4 entries)
- Dependency checker
- Execution control
- Instruction fetch/decode

Critical sections:
- Scoreboard management (lines ~80-110)
- Dependency checking (lines ~115-140)
- Execution dispatch (lines ~180-230)
```

### register_file.sv
```
Lines of code: ~65
Key features:
- 32 registers
- Dual read ports
- Single write port
- Data forwarding

Study points:
- Initialization (lines ~25-35)
- Forwarding logic (lines ~45-60)
```

### alu.sv
```
Lines of code: ~25
Complexity: Simple
Key point: Combinational logic (1-cycle latency)
```

### multiplier.sv
```
Lines of code: ~55
Key features:
- 3-stage pipeline
- Busy signal
- Valid signal

Study points:
- Pipeline stages (lines ~20-45)
- Timing behavior
```

### instruction_memory.sv
```
Lines of code: ~60
Key features:
- Pre-loaded program
- R-type encoding
- Helper function

Modify here to: Change the test program
```

### testbench.sv
```
Lines of code: ~120
Key features:
- Self-checking
- Detailed reporting
- Timeout watchdog
- Signal monitoring

Outputs:
- Console logs
- VCD waveform file
- Pass/fail status
```

---

## Build System

### Makefile Targets
```bash
make            # Compile and simulate
make compile    # Compile only
make simulate   # Run simulation only
make view       # Open GTKwave
make run        # Do everything
make clean      # Remove generated files
make help       # Show help
```

### Generated Files
- **ilp_processor.vvp** - Compiled simulation executable
- **ilp_processor.vcd** - Waveform dump file

---

## Waveform Analysis

### GTKwave Save File: ilp_processor.gtkw
Pre-configured signal groups:
1. Control signals (clk, reset, pc, done)
2. Execution units (mul_busy, mul_valid, alu_valid)
3. Scoreboard status (valid, issued, completed for each instruction)
4. Register busy bits
5. Register file values (R1-R7)
6. ALU signals
7. Multiplier signals
8. Register file control

**Load it:** `gtkwave ilp_processor.vcd ilp_processor.gtkw`

---

## Key Concepts Map

```
ILP (Instruction Level Parallelism)
├── Dependencies
│   ├── RAW (Read After Write) ◄── Main focus
│   ├── WAR (Write After Read)
│   └── WAW (Write After Write)
│
├── Techniques
│   ├── Scoreboarding ◄── Implemented here
│   ├── Tomasulo's Algorithm
│   └── Register Renaming
│
├── Benefits
│   ├── Higher throughput
│   ├── Better resource utilization
│   └── Hides latency
│
└── Limitations
    ├── True dependencies
    ├── Resource conflicts
    └── Checking overhead
```

---

## Testing & Verification

### Test Program
```
Input:  R1=2, R2=3, R5=4, R7=5
Output: R1=14, R3=6, R4=6, R6=8

Instructions: 4
Cycles (with ILP): ~6-7
Cycles (without ILP): ~9-10
Speedup: 30-40%
```

### Verification Points
✓ Correctness: Register values match expected  
✓ Timing: Parallel execution observed  
✓ Dependencies: Instruction 3 waits correctly  
✓ Resource management: No conflicts  

---

## Extension Ideas

### Easy (1-2 hours)
- [ ] Change MUL latency
- [ ] Reorder instructions
- [ ] Add 5th instruction

### Medium (3-5 hours)
- [ ] Add second ALU
- [ ] Implement SUB operation
- [ ] Add more test programs

### Hard (1-2 days)
- [ ] Register renaming
- [ ] Branch prediction
- [ ] Memory operations

### Very Hard (1+ week)
- [ ] Tomasulo's algorithm
- [ ] Superscalar execution
- [ ] Full MIPS ISA subset

---

## Troubleshooting Guide

### Compilation Errors
```bash
# Check syntax
iverilog -g2012 -Wall processor.sv

# Check tool version
iverilog -v
```

### Simulation Issues
```bash
# Verbose output
vvp -v ilp_processor.vvp

# Check for crashes
echo $?  # Should be 0
```

### Waveform Problems
```bash
# Verify VCD exists
ls -lh ilp_processor.vcd

# Check size (should be ~50-100KB)
# If 0 bytes, simulation didn't complete
```

### Wrong Results
- [ ] Check register initialization
- [ ] Verify instruction encoding
- [ ] Check dependency logic
- [ ] Review timing in waveforms

---

## Contact & Support

### For Students
1. Read documentation first
2. Check QUICK_REFERENCE.md
3. Review waveforms in GTKwave
4. Ask specific questions with evidence

### For Instructors
- All source code is well-commented
- LAB_WORKSHEET.md provides grading rubric
- Easily extensible for more complex assignments

---

## License & Attribution

**Course:** ECE 460 - Independent Study on GPU Architecture  
**Prerequisites:** ECE 251 Computer Architecture  
**Created:** October 2, 2025  
**License:** Educational use only  

---

## Quick Commands Reference

```bash
# Full workflow
cd /Users/rob/odrive/googledrive/dev/ece460/sv-ilp
make run

# Step by step
make compile
make simulate
make view

# Clean and restart
make clean
make

# Just view existing waveforms
make view
```

---

**Total Project Size:**
- Source code: ~700 lines
- Documentation: ~3000 lines
- Total files: 13
- Time to complete: 2-4 hours for students

**Learning Value:** ⭐⭐⭐⭐⭐
- Fundamental ILP concepts
- Hands-on SystemVerilog experience
- Real performance analysis
- Foundation for GPU understanding
