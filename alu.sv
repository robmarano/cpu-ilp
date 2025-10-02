// alu.sv - Arithmetic Logic Unit for ADD operations
// Simple ALU with 1-cycle latency for ADD instructions

`timescale 1ns/1ps

module alu (
    input  logic [31:0] operand1,
    input  logic [31:0] operand2,
    input  logic [1:0]  operation,  // 00=ADD, 01=SUB, 10=AND, 11=OR
    output logic [31:0] result,
    output logic        valid
);

    // Combinational logic for ALU operations
    always_comb begin
        valid = 1'b1;  // ALU result is always valid immediately
        case (operation)
            2'b00: result = operand1 + operand2;  // ADD
            2'b01: result = operand1 - operand2;  // SUB
            2'b10: result = operand1 & operand2;  // AND
            2'b11: result = operand1 | operand2;  // OR
            default: result = 32'h0;
        endcase
    end
    
endmodule
