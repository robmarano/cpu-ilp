// multiplier.sv - 3-cycle latency multiplier unit
// Demonstrates pipelining and stalls in the processor

`timescale 1ns/1ps

module multiplier (
    input  logic        clk,
    input  logic        reset,
    input  logic        start,       // Start multiplication
    input  logic [31:0] operand1,
    input  logic [31:0] operand2,
    output logic [31:0] result,
    output logic        valid,       // Result is valid
    output logic        busy         // Multiplier is busy
);

    // Pipeline registers for 3-cycle latency
    logic [31:0] stage1_result, stage2_result, stage3_result;
    logic        stage1_valid, stage2_valid, stage3_valid;
    
    always_ff @(posedge clk) begin
        if (reset) begin
            stage1_result <= 32'h0;
            stage2_result <= 32'h0;
            stage3_result <= 32'h0;
            stage1_valid <= 1'b0;
            stage2_valid <= 1'b0;
            stage3_valid <= 1'b0;
            result <= 32'h0;
            valid <= 1'b0;
        end else begin
            // Cycle 1: Start multiplication
            if (start) begin
                stage1_result <= operand1 * operand2;  // Start computation
                stage1_valid <= 1'b1;
                $display("Time=%0t: MUL started: %0d * %0d", $time, operand1, operand2);
            end else begin
                stage1_valid <= 1'b0;
            end
            
            // Cycle 2: Continue pipeline
            stage2_result <= stage1_result;
            stage2_valid <= stage1_valid;
            
            // Cycle 3: Final stage
            stage3_result <= stage2_result;
            stage3_valid <= stage2_valid;
            
            // Output: Result available after 3 cycles
            result <= stage3_result;
            valid <= stage3_valid;
            
            if (stage3_valid) begin
                $display("Time=%0t: MUL completed: result = %0d (0x%h)", 
                         $time, stage3_result, stage3_result);
            end
        end
    end
    
    // Busy signal: high when multiplication is in progress
    assign busy = stage1_valid || stage2_valid || stage3_valid;
    
endmodule
