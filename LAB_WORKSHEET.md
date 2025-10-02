# Lab Exercise: Instruction Level Parallelism

**ECE 460 - Independent Study on GPU Architecture**

Student Name: _______________________
Date: _______________________

## Pre-Lab Preparation

Read the following before starting:
- [ ] README.md (architecture overview)
- [ ] QUICK_REFERENCE.md (instruction encoding)
- [ ] EXECUTION_TIMELINE.md (expected behavior)

## Part 1: Understanding the Baseline (20 points)

### 1.1 Compilation and Simulation (5 points)

Compile and run the baseline design:
```bash
cd /Users/rob/odrive/googledrive/dev/ece460/sv-ilp
make
```

**Q1.1:** Did the simulation complete successfully? _______

**Q1.2:** What are the final values of these registers?
- R1 = _______
- R3 = _______
- R4 = _______
- R6 = _______

**Q1.3:** According to the simulation output, how many cycles did the processor take? _______

### 1.2 Waveform Analysis (15 points)

Open the waveforms:
```bash
make view
```

**Q1.4:** At what cycle does instruction 0 (MUL) issue?
Cycle: _______

**Q1.5:** At what cycle does instruction 0 (MUL) complete?
Cycle: _______

**Q1.6:** How many cycles did the MUL take? _______

**Q1.7:** At what cycle does instruction 1 (ADD R4) issue?
Cycle: _______

**Q1.8:** At what cycle does instruction 2 (ADD R6) issue?
Cycle: _______

**Q1.9:** Do instructions 1 and 2 execute in parallel? _______

**Q1.10:** At what cycle does instruction 3 (ADD R1) issue?
Cycle: _______

**Q1.11:** Why did instruction 3 have to wait?
```
Answer:
_________________________________________________________________
_________________________________________________________________
```

**Q1.12:** What is the value of `register_busy` when instruction 3 is waiting?
Binary: _________________________
Which registers are busy? _______

## Part 2: Dependency Analysis (15 points)

### 2.1 Data Dependencies (10 points)

Fill in the dependency table:

```
┌──────┬──────────┬──────────┬────────────────────┬─────────────┐
│Instr │  Reads   │  Writes  │    Depends On      │ Why Wait?   │
├──────┼──────────┼──────────┼────────────────────┼─────────────┤
│  0   │          │          │                    │             │
├──────┼──────────┼──────────┼────────────────────┼─────────────┤
│  1   │          │          │                    │             │
├──────┼──────────┼──────────┼────────────────────┼─────────────┤
│  2   │          │          │                    │             │
├──────┼──────────┼──────────┼────────────────────┼─────────────┤
│  3   │          │          │                    │             │
└──────┴──────────┴──────────┴────────────────────┴─────────────┘
```

### 2.2 Critical Path (5 points)

**Q2.1:** Which instruction is on the critical path (takes longest to complete)?
Instruction: _______

**Q2.2:** What is the critical path length in cycles?
Cycles: _______

**Q2.3:** Could we speed this up by adding a second ALU? Why or why not?
```
Answer:
_________________________________________________________________
_________________________________________________________________
```

## Part 3: Experiments (30 points)

### 3.1 Experiment 1: Reorder Instructions (10 points)

Swap instructions 0 and 1 in `instruction_memory.sv`:
```systemverilog
// New order:
memory[0] = encode_rtype(...); // Make this ADD R4, R1, R5
memory[1] = encode_rtype(...); // Make this MUL R3, R1, R2
// Keep 2 and 3 the same
```

Recompile and run: `make clean && make`

**Q3.1:** Do you get the same final register values? _______

**Q3.2:** How many cycles did it take now? _______

**Q3.3:** Did the reordering improve, worsen, or not affect performance?
_________________________________________________________________

**Q3.4:** Explain why:
```
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________
```

### 3.2 Experiment 2: Add Dependency (10 points)

Modify instruction 1 to use R3 instead of R1:
```systemverilog
// Change:
memory[1] = encode_rtype(OPCODE_RTYPE, 5'd3, 5'd5, 5'd4, 5'd0, FUNCT_ADD);
// This is: ADD R4, R3, R5 (now depends on MUL!)
```

Recompile and run: `make clean && make`

**Q3.5:** What is R4 now? _______

**Q3.6:** Is this the correct value? (R4 should = R3 + R5 = 6 + 4 = 10) _______

**Q3.7:** At what cycle does instruction 1 issue now? _______

**Q3.8:** Why did it have to wait?
```
_________________________________________________________________
_________________________________________________________________
```

**Q3.9:** How many total cycles now? _______

**Q3.10:** Did adding the dependency hurt performance? _______

### 3.3 Experiment 3: Change MUL Latency (10 points)

In `multiplier.sv`, change to 5-cycle latency:
```systemverilog
// Add two more pipeline stages
logic [31:0] stage4_result, stage5_result;
logic        stage4_valid, stage5_valid;

// In the always_ff block:
stage4_result <= stage3_result;
stage4_valid <= stage3_valid;
stage5_result <= stage4_result;
stage5_valid <= stage4_valid;

// Change output:
result <= stage5_result;
valid <= stage5_valid;

// Update busy:
assign busy = stage1_valid || stage2_valid || stage3_valid || 
              stage4_valid || stage5_valid;
```

Recompile and run: `make clean && make`

**Q3.11:** How many cycles total now? _______

**Q3.12:** Did instructions 1 and 2 still execute in parallel with MUL? _______

**Q3.13:** What is the speedup factor now?
```
Without ILP: _________ cycles (sequential)
With ILP:    _________ cycles (parallel)
Speedup:     _________ x
```

**Q3.14:** What does this tell you about long-latency operations and ILP?
```
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________
```

## Part 4: Design Questions (20 points)

### 4.1 Architecture Understanding (10 points)

**Q4.1:** What is the purpose of the scoreboard?
```
_________________________________________________________________
_________________________________________________________________
```

**Q4.2:** What is the purpose of the `register_busy` bit vector?
```
_________________________________________________________________
_________________________________________________________________
```

**Q4.3:** Why do we need both an ALU and a separate multiplier?
```
_________________________________________________________________
_________________________________________________________________
```

**Q4.4:** What would happen if we removed the dependency checker?
```
_________________________________________________________________
_________________________________________________________________
```

**Q4.5:** In a real processor, what other types of dependencies exist besides RAW?
```
_________________________________________________________________
_________________________________________________________________
```

### 4.2 Performance Analysis (10 points)

**Q4.6:** Calculate IPC (Instructions Per Cycle) for the baseline:
```
IPC = Total Instructions / Total Cycles
    = _______ / _______ = _______
```

**Q4.7:** If we added a second MUL unit, would performance improve? Why or why not?
```
_________________________________________________________________
_________________________________________________________________
```

**Q4.8:** What is the maximum IPC this design could achieve?
```
IPC_max = _______ 

Explanation:
_________________________________________________________________
_________________________________________________________________
```

**Q4.9:** How is this relevant to GPU design?
```
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________
```

**Q4.10:** What are the main limitations preventing higher ILP in this design?
```
1. _____________________________________________________________
2. _____________________________________________________________
3. _____________________________________________________________
```

## Part 5: Extension (15 points - Extra Credit)

Add a 5th instruction that demonstrates more parallelism:

**Q5.1:** Design a new instruction that could execute in parallel with existing ones:
```
Instruction 4: _________ R___, R___, R___

Why can it execute in parallel?
_________________________________________________________________
_________________________________________________________________
```

**Q5.2:** Implement it in `instruction_memory.sv` and run:
```bash
make clean && make
```

Did it work? _______

**Q5.3:** How many cycles total now? _______

**Q5.4:** What is the new IPC? _______

## Summary and Reflection (10 points)

**Q6.1:** What is the main benefit of ILP?
```
_________________________________________________________________
_________________________________________________________________
```

**Q6.2:** What are the main challenges in exploiting ILP?
```
_________________________________________________________________
_________________________________________________________________
```

**Q6.3:** How does this relate to GPU architecture?
```
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________
```

**Q6.4:** What was the most interesting thing you learned?
```
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________
```

---

## Submission Checklist

- [ ] All questions answered
- [ ] All experiments completed
- [ ] Waveform screenshots attached (optional)
- [ ] Code modifications documented
- [ ] Results verified

**Total Points: 100 + 15 extra credit**

**Instructor Comments:**
```




```

**Grade: _______ / 100**
