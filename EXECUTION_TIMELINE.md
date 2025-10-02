# ILP Execution Timeline Visualization

## Program Execution Timeline

### Sequential Execution (No ILP) - ~9 cycles
```
         Cycle:  0    1    2    3    4    5    6    7    8    9
                ┌────┬────┬────┬────┬────┬────┬────┬────┬────┬────┐
Instr 0 (MUL): │ F  │ D  │ E1 │ E2 │ E3 │ WB │    │    │    │    │
                ├────┼────┼────┼────┼────┼────┼────┼────┼────┼────┤
Instr 1 (ADD): │    │ F  │ D  │ .. │ .. │ .. │ E  │ WB │    │    │
                ├────┼────┼────┼────┼────┼────┼────┼────┼────┼────┤
Instr 2 (ADD): │    │    │ F  │ D  │ .. │ .. │ .. │ E  │ WB │    │
                ├────┼────┼────┼────┼────┼────┼────┼────┼────┼────┤
Instr 3 (ADD): │    │    │    │ F  │ D  │ .. │ .. │ .. │ E  │ WB │
                └────┴────┴────┴────┴────┴────┴────┴────┴────┴────┘

Legend:
  F   = Fetch
  D   = Decode
  E   = Execute (E1, E2, E3 for multi-cycle)
  WB  = Writeback
  ..  = Stall (waiting for pipeline to clear)

Problem: Instructions stall waiting for commit stage
```

### With ILP (Parallel Execution) - ~6 cycles
```
         Cycle:  0    1    2    3    4    5    6    7
                ┌────┬────┬────┬────┬────┬────┬────┬────┐
Instr 0 (MUL): │ F  │ D  │ E1 │ E2 │ E3 │ WB │    │    │
                ├────┼────┼────┼────┼────┼────┼────┼────┤
Instr 1 (ADD): │    │ F  │ D  │ E  │ WB │    │    │    │  ◄── Executes in parallel!
                ├────┼────┼────┼────┼────┼────┼────┼────┤
Instr 2 (ADD): │    │    │ F  │ D  │ E  │ WB │    │    │  ◄── Executes in parallel!
                ├────┼────┼────┼────┼────┼────┼────┼────┤
Instr 3 (ADD): │    │    │    │ F  │ D  │ .. │ E  │ WB │  ◄── Waits for dependencies
                └────┴────┴────┴────┴────┴────┴────┴────┘

Benefits:
  - Instructions 1 and 2 don't wait for MUL to complete
  - They execute as soon as their operands are ready
  - Instruction 3 correctly waits for R4 and R6
  
Speedup: 9 cycles → 6 cycles = 1.5x faster (50% improvement)
```

## Dependency Graph

```
                    ┌─────────────────┐
                    │   Instr 0: MUL  │
                    │   R3 = R1 * R2  │
                    │   (uses R1, R2) │
                    └─────────────────┘
                            │
                            │ (no dependencies from MUL)
                            ▼
        ┌───────────────────────────────────────┐
        │                                       │
┌───────▼──────────┐              ┌────────────▼─────┐
│   Instr 1: ADD   │              │  Instr 2: ADD   │
│   R4 = R1 + R5   │              │  R6 = R2 + R7   │
│   (uses R1, R5)  │◄─ PARALLEL ─▶│  (uses R2, R7)  │
└───────┬──────────┘              └────────────┬─────┘
        │                                       │
        │ (R4 ready)                 (R6 ready)│
        └───────────────┬───────────────────────┘
                        │
                        ▼
                ┌───────────────┐
                │ Instr 3: ADD  │
                │ R1 = R4 + R6  │
                │ (uses R4, R6) │
                └───────────────┘
                        │
                        ▼
                   (Done: R1=14)

Key Observations:
• Instrs 1 & 2 have no dependencies → Execute in parallel
• Instr 3 depends on both 1 & 2 → Must wait
• MUL is independent but takes longer
```

## Register Dependency Table

```
┌──────┬──────────┬──────────┬──────────┬────────────────────────────┐
│Instr │  Reads   │  Writes  │ Depends  │         Status             │
│      │          │          │    On    │                            │
├──────┼──────────┼──────────┼──────────┼────────────────────────────┤
│  0   │  R1, R2  │    R3    │  (none)  │ ✓ Ready immediately        │
├──────┼──────────┼──────────┼──────────┼────────────────────────────┤
│  1   │  R1, R5  │    R4    │  (none)  │ ✓ Ready immediately        │
├──────┼──────────┼──────────┼──────────┼────────────────────────────┤
│  2   │  R2, R7  │    R6    │  (none)  │ ✓ Ready immediately        │
├──────┼──────────┼──────────┼──────────┼────────────────────────────┤
│  3   │  R4, R6  │    R1    │  1 & 2   │ ✗ Must wait for R4, R6     │
└──────┴──────────┴──────────┴──────────┴────────────────────────────┘
```

## Scoreboard State Transitions

### Instruction 0 (MUL R3, R1, R2)
```
Cycle 0: [ Invalid ] → Fetch instruction
Cycle 1: [ Valid, Not Issued ] → Decode, check deps
Cycle 2: [ Valid, Issued ] → Start MUL (cycle 1 of 3)
Cycle 3: [ Valid, Issued ] → MUL executing (cycle 2 of 3)
Cycle 4: [ Valid, Issued ] → MUL executing (cycle 3 of 3)
Cycle 5: [ Valid, Issued, Completed ] → Writeback R3=6
```

### Instruction 1 (ADD R4, R1, R5)
```
Cycle 1: [ Invalid ] → Fetch instruction
Cycle 2: [ Valid, Not Issued ] → Decode, check deps
Cycle 3: [ Valid, Issued ] → Execute ADD (1 cycle)
Cycle 4: [ Valid, Issued, Completed ] → Writeback R4=6
```

### Instruction 2 (ADD R6, R2, R7)
```
Cycle 2: [ Invalid ] → Fetch instruction
Cycle 3: [ Valid, Not Issued ] → Decode, check deps
Cycle 4: [ Valid, Issued ] → Execute ADD (1 cycle)
Cycle 5: [ Valid, Issued, Completed ] → Writeback R6=8
```

### Instruction 3 (ADD R1, R4, R6)
```
Cycle 3: [ Invalid ] → Fetch instruction
Cycle 4: [ Valid, Not Issued ] → Decode, BLOCKED on R4
Cycle 5: [ Valid, Not Issued ] → Still BLOCKED on R6
Cycle 6: [ Valid, Issued ] → R4 & R6 ready, Execute ADD
Cycle 7: [ Valid, Issued, Completed ] → Writeback R1=14
```

## Register Busy Bit Timeline

```
         Cycle:  0    1    2    3    4    5    6    7
                ┌────┬────┬────┬────┬────┬────┬────┬────┐
R1 busy bit:   │ 0  │ 0  │ 0  │ 0  │ 0  │ 0  │ 1  │ 0  │
                ├────┼────┼────┼────┼────┼────┼────┼────┤
R3 busy bit:   │ 0  │ 0  │ 1  │ 1  │ 1  │ 0  │ 0  │ 0  │
                ├────┼────┼────┼────┼────┼────┼────┼────┤
R4 busy bit:   │ 0  │ 0  │ 0  │ 1  │ 0  │ 0  │ 0  │ 0  │
                ├────┼────┼────┼────┼────┼────┼────┼────┤
R6 busy bit:   │ 0  │ 0  │ 0  │ 0  │ 1  │ 0  │ 0  │ 0  │
                └────┴────┴────┴────┴────┴────┴────┴────┘

Note: Busy bit set when instruction issued, cleared when completed
      Instruction 3 can't issue while R4 or R6 are busy
```

## Execution Unit Usage

```
         Cycle:  0    1    2    3    4    5    6    7
                ┌────┬────┬────┬────┬────┬────┬────┬────┐
ALU:           │    │    │    │ I1 │ I2 │    │ I3 │    │
                ├────┼────┼────┼────┼────┼────┼────┼────┤
Multiplier:    │    │    │ I0 │ I0 │ I0 │    │    │    │
                └────┴────┴────┴────┴────┴────┴────┴────┘

Utilization:
  - ALU: 3/7 cycles = 43%
  - Multiplier: 3/7 cycles = 43%
  - Combined: 6/14 slots = 43%

Room for improvement:
  - Add more instructions to fill gaps
  - Add more execution units
  - Reduce dependencies
```

## Data Flow Diagram

```
Initial State (Cycle 0):
┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐
│ R1  │  │ R2  │  │ R3  │  │ R4  │  │ R5  │  │ R6  │  │ R7  │
│  2  │  │  3  │  │  0  │  │  0  │  │  4  │  │  0  │  │  5  │
└─────┘  └─────┘  └─────┘  └─────┘  └─────┘  └─────┘  └─────┘

After Instr 0 (MUL R3, R1, R2) completes:
┌─────┐  ┌─────┐  ┌─────┐
│ R1  │  │ R2  │  │ R3  │
│  2  ├─►│  3  ├─►│  6  │ ← 2 * 3 = 6
└─────┘  └─────┘  └─────┘

After Instr 1 (ADD R4, R1, R5) completes:
┌─────┐  ┌─────┐  ┌─────┐
│ R1  │  │ R5  │  │ R4  │
│  2  ├─►│  4  ├─►│  6  │ ← 2 + 4 = 6
└─────┘  └─────┘  └─────┘

After Instr 2 (ADD R6, R2, R7) completes:
┌─────┐  ┌─────┐  ┌─────┐
│ R2  │  │ R7  │  │ R6  │
│  3  ├─►│  5  ├─►│  8  │ ← 3 + 5 = 8
└─────┘  └─────┘  └─────┘

After Instr 3 (ADD R1, R4, R6) completes:
┌─────┐  ┌─────┐  ┌─────┐
│ R4  │  │ R6  │  │ R1  │
│  6  ├─►│  8  ├─►│ 14  │ ← 6 + 8 = 14
└─────┘  └─────┘  └─────┘

Final State:
┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐
│ R1  │  │ R2  │  │ R3  │  │ R4  │  │ R5  │  │ R6  │  │ R7  │
│ 14  │  │  3  │  │  6  │  │  6  │  │  4  │  │  8  │  │  5  │
└─────┘  └─────┘  └─────┘  └─────┘  └─────┘  └─────┘  └─────┘
```

## Key Takeaways

### 1. ILP Benefits
- ✓ Independent instructions execute in parallel
- ✓ Long-latency operations don't block everything
- ✓ Significant speedup (30-50% in this example)

### 2. ILP Limitations
- ✗ Data dependencies limit parallelism
- ✗ Resource conflicts (only 1 multiplier)
- ✗ Overhead of dependency checking

### 3. Real-World Applications
This same principle used in:
- Modern CPUs (Intel, AMD, ARM)
- GPUs (thousands of parallel operations!)
- DSPs (digital signal processors)
- Network processors

---

**Use this diagram alongside waveforms in GTKwave for best understanding!**
