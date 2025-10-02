// instruction_memory.sv - Instruction Memory with test program
// Contains the 4-instruction program demonstrating ILP

`timescale 1ns/1ps

module instruction_memory (
    input  logic [3:0]  address,      // Word-aligned address (4 instructions)
    output logic [31:0] instruction
);

    // Instruction format (R-type):
    // [31:26] opcode, [25:21] rs, [20:16] rt, [15:11] rd, [10:6] shamt, [5:0] funct
    
    // Define opcodes and function codes
    localparam OPCODE_RTYPE = 6'b000000;
    localparam FUNCT_ADD    = 6'b100000;
    localparam FUNCT_MUL    = 6'b011000;  // Custom function code for MUL
    
    // Program instructions demonstrating ILP:
    // 0: MUL R3, R1, R2   (3-cycle latency, will stall the commit stage)
    // 1: ADD R4, R1, R5   (1-cycle, independent, can execute early)
    // 2: ADD R6, R2, R7   (1-cycle, independent, can execute early)
    // 3: ADD R1, R4, R6   (depends on instructions 1 and 2)
    
    logic [31:0] memory [0:3];
    
    // Instruction encoding helper function
    function automatic [31:0] encode_rtype(
        input [5:0] opcode,
        input [4:0] rs,
        input [4:0] rt,
        input [4:0] rd,
        input [4:0] shamt,
        input [5:0] funct
    );
        return {opcode, rs, rt, rd, shamt, funct};
    endfunction
    
    initial begin
        // Instruction 0: MUL R3, R1, R2
        memory[0] = encode_rtype(OPCODE_RTYPE, 5'd1, 5'd2, 5'd3, 5'd0, FUNCT_MUL);
        
        // Instruction 1: ADD R4, R1, R5
        memory[1] = encode_rtype(OPCODE_RTYPE, 5'd1, 5'd5, 5'd4, 5'd0, FUNCT_ADD);
        
        // Instruction 2: ADD R6, R2, R7
        memory[2] = encode_rtype(OPCODE_RTYPE, 5'd2, 5'd7, 5'd6, 5'd0, FUNCT_ADD);
        
        // Instruction 3: ADD R1, R4, R6
        memory[3] = encode_rtype(OPCODE_RTYPE, 5'd4, 5'd6, 5'd1, 5'd0, FUNCT_ADD);
        
        // Display the program
        $display("=== Instruction Memory Initialized ===");
        $display("0x00: MUL R3, R1, R2  (R3 = R1 * R2 = 2 * 3 = 6, 3-cycle latency)");
        $display("0x04: ADD R4, R1, R5  (R4 = R1 + R5 = 2 + 4 = 6, independent)");
        $display("0x08: ADD R6, R2, R7  (R6 = R2 + R7 = 3 + 5 = 8, independent)");
        $display("0x0C: ADD R1, R4, R6  (R1 = R4 + R6 = 6 + 8 = 14, depends on 1&2)");
        $display("=====================================\n");
    end
    
    // Asynchronous read - direct assignment based on address
    always_comb begin
        case (address)
            4'd0:    instruction = memory[0];
            4'd4:    instruction = memory[1];
            4'd8:    instruction = memory[2];
            4'd12:   instruction = memory[3];
            default: instruction = 32'h0;
        endcase
    end
    
endmodule