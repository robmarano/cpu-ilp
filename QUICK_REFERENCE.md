# Quick Reference: ILP Processor

## Instruction Encoding (R-Type)

```
 31    26 25   21 20   16 15   11 10    6 5     0
+--------+-------+-------+-------+-------+-------+
| opcode |  rs   |  rt   |  rd   | shamt | funct |
+--------+-------+-------+-------+-------+-------+
```

- **opcode**: 000000 (R-type instructions)
- **rs**: Source register 1
- **rt**: Source register 2
- **rd**: Destination register
- **shamt**: Shift amount (unused here)
- **funct**: Function code (100000=ADD, 011000=MUL)

## Test Program Breakdown

### Instruction 0: MUL R3, R1, R2
```
Encoding: 0x00221818
Operation: R3 = R1 * R2 = 2 * 3 = 6
Latency: 3 cycles
Dependencies: None (uses initial register values)
Can execute: Immediately
```

### Instruction 1: ADD R4, R1, R5
```
Encoding: 0x00252020
Operation: R4 = R1 + R5 = 2 + 4 = 6
Latency: 1 cycle
Dependencies: None (uses initial register values)
Can execute: Immediately, in parallel with MUL
```

### Instruction 2: ADD R6, R2, R7
```
Encoding: 0x00473020
Operation: R6 = R2 + R7 = 3 + 5 = 8
Latency: 1 cycle
Dependencies: None (uses initial register values)
Can execute: Immediately, in parallel with MUL and ADD #1
```

### Instruction 3: ADD R1, R4, R6
```
Encoding: 0x00860820
Operation: R1 = R4 + R6 = 6 + 8 = 14
Latency: 1 cycle
Dependencies: 
  - RAW on R4 (written by instruction 1)
  - RAW on R6 (written by instruction 2)
Can execute: Only after instructions 1 and 2 complete
```

## Execution Timeline (Expected)

### Without ILP (Sequential):
```
Cycle: 0  1  2  3  4  5  6  7  8  9
Inst0: F  D  E  E  E  W              (MUL takes 3 cycles)
Inst1:    F  D  .  .  .  E  W        (stalls waiting for MUL commit)
Inst2:       F  D  .  .  .  E  W     (stalls)
Inst3:          F  D  .  .  .  E  W  (stalls + waits for deps)

Total: ~9-10 cycles
```

### With ILP (Parallel):
```
Cycle: 0  1  2  3  4  5  6  7
Inst0: F  D  E  E  E  W           (MUL)
Inst1:    F  D  E  W              (executes in parallel!)
Inst2:       F  D  E  W           (executes in parallel!)
Inst3:          F  D  .  E  W     (waits for R4, R6)

Total: ~6-7 cycles
Speedup: 30-40%
```

Legend:
- F = Fetch
- D = Decode
- E = Execute
- W = Writeback
- . = Stall/Wait

## Key Data Structures

### Scoreboard Entry
```systemverilog
typedef struct packed {
    logic [31:0] instruction;  // Full instruction
    logic [4:0]  dest_reg;     // Destination register
    logic        valid;         // Entry is valid
    logic        issued;        // Sent to execution unit
    logic        completed;     // Execution finished
    logic        is_mul;        // Is multiplication?
} scoreboard_entry_t;
```

### Register Busy Bits
```
Bit vector: [31:0]
Bit N = 1: Register N is being written (busy)
Bit N = 0: Register N is available
```

## Debug Signals to Monitor

| Signal | Purpose |
|--------|---------|
| `scoreboard[i].issued` | When instruction i sent to execution unit |
| `scoreboard[i].completed` | When instruction i finishes |
| `register_busy[N]` | Whether register N has pending write |
| `mul_busy` | Multiplier is occupied |
| `mul_valid` | Multiplier result ready |
| `rf.registers[N]` | Current value of register N |

## Common Pitfalls

1. **Reading incomplete data**: Instruction 3 must not read R4/R6 before they're written
2. **Resource conflicts**: Only one MUL can execute at a time
3. **Register R0**: Always reads as 0, writes are ignored
4. **Timing**: Results available on next clock after write_enable

## Performance Metrics

Calculate ILP effectiveness:

```
IPC (Instructions Per Cycle) = Total Instructions / Total Cycles
                              = 4 / ~6-7 = 0.57-0.67

Speedup = Sequential Time / Parallel Time
        = 9 / 6.5 ≈ 1.38x (38% faster)

Efficiency = IPC / Number of Execution Units
           = 0.6 / 2 = 30% (room for improvement!)
```

## Experiment Ideas

1. **Vary MUL latency**: Try 5 or 10 cycles - how does it affect speedup?
2. **Add more ALUs**: Can instructions 1 and 2 execute simultaneously?
3. **Reorder instructions**: What if MUL was instruction 3?
4. **Add dependencies**: What if instruction 1 used R3?
5. **More instructions**: Add a 5th instruction that uses R1

## GTKwave Tips

1. **Zoom to interesting region**: Right-click and drag on timeline
2. **Change data format**: Right-click signal → Data Format → Decimal/Hex
3. **Add markers**: Click timeline to add timing markers
4. **Compare signals**: Select multiple signals in same group
5. **Save layout**: File → Write Save File (auto-loaded on next open)

## Questions to Answer While Viewing Waveforms

1. At what cycle does each instruction issue?
2. At what cycle does each instruction complete?
3. Which instructions execute in parallel?
4. When does the register_busy signal change?
5. How many cycles does the MUL take?
6. When does instruction 3 become ready to execute?

---

**Pro Tip**: Use `$display()` statements in your code to print custom debug messages during simulation!
