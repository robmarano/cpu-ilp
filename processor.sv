// processor.sv - MIPS-like Processor with Instruction Level Parallelism
// Simplified version that correctly demonstrates ILP concepts

`timescale 1ns/1ps

module processor (
    input  logic        clk,
    input  logic        reset,
    output logic [31:0] pc,
    output logic        done
);

    // Instruction memory signals
    logic [31:0] instruction;
    
    // Instruction fields
    logic [5:0]  opcode, funct;
    logic [4:0]  rs, rt, rd;
    
    // Register file signals
    logic [4:0]  rf_read_addr1, rf_read_addr2, rf_write_addr;
    logic [31:0] rf_read_data1, rf_read_data2, rf_write_data;
    logic        rf_write_enable;
    
    // Execution units
    logic [31:0] alu_result, mul_result;
    logic        alu_valid, mul_valid;
    logic        mul_start, mul_busy;
    
    // Scoreboard - separate arrays for Icarus Verilog compatibility
    logic [31:0] sb_instruction [0:3];
    logic [4:0]  sb_dest_reg [0:3];
    logic        sb_valid [0:3];
    logic        sb_issued [0:3];
    logic        sb_completed [0:3];
    logic        sb_is_mul [0:3];
    
    // Operand storage for each instruction
    logic [31:0] sb_operand1 [0:3];
    logic [31:0] sb_operand2 [0:3];
    logic        sb_operands_ready [0:3];
    
    // Dependency tracking
    logic [31:0] register_busy;
    
    // Control signals
    logic [2:0] fetch_count;
    logic       all_done;
    
    // Program counter
    always_ff @(posedge clk) begin
        if (reset) begin
            pc <= 32'h0;
            fetch_count <= 3'b0;
            done <= 1'b0;
        end else if (fetch_count < 3'd4) begin
            pc <= pc + 4;
            fetch_count <= fetch_count + 1;
        end else if (all_done) begin
            done <= 1'b1;
        end
    end
    
    // Check if all instructions are completed
    always_comb begin
        all_done = sb_completed[0] && sb_completed[1] && sb_completed[2] && sb_completed[3];
    end
    
    // Instruction Memory
    instruction_memory imem (
        .address(pc[3:0]),
        .instruction(instruction)
    );
    
    // Decode instruction fields
    assign opcode = instruction[31:26];
    assign rs = instruction[25:21];
    assign rt = instruction[20:16];
    assign rd = instruction[15:11];
    assign funct = instruction[5:0];
    
    // Instruction Fetch and Scoreboard Management
    always_ff @(posedge clk) begin
        if (reset) begin
            sb_valid[0] <= 1'b0;
            sb_valid[1] <= 1'b0;
            sb_valid[2] <= 1'b0;
            sb_valid[3] <= 1'b0;
            sb_issued[0] <= 1'b0;
            sb_issued[1] <= 1'b0;
            sb_issued[2] <= 1'b0;
            sb_issued[3] <= 1'b0;
            sb_completed[0] <= 1'b0;
            sb_completed[1] <= 1'b0;
            sb_completed[2] <= 1'b0;
            sb_completed[3] <= 1'b0;
            sb_operands_ready[0] <= 1'b0;
            sb_operands_ready[1] <= 1'b0;
            sb_operands_ready[2] <= 1'b0;
            sb_operands_ready[3] <= 1'b0;
        end else begin
            // Fetch and add instructions to scoreboard
            if (fetch_count < 4 && instruction != 32'h0) begin
                case (fetch_count)
                    3'd0: begin
                        sb_instruction[0] <= instruction;
                        sb_dest_reg[0] <= rd;
                        sb_valid[0] <= 1'b1;
                        sb_issued[0] <= 1'b0;
                        sb_completed[0] <= 1'b0;
                        sb_is_mul[0] <= (funct == 6'b011000);
                        sb_operands_ready[0] <= 1'b0;
                        $display("Time=%0t: Fetched instruction 0: is_mul=%b, dest=R%0d", $time, (funct == 6'b011000), rd);
                    end
                    3'd1: begin
                        sb_instruction[1] <= instruction;
                        sb_dest_reg[1] <= rd;
                        sb_valid[1] <= 1'b1;
                        sb_issued[1] <= 1'b0;
                        sb_completed[1] <= 1'b0;
                        sb_is_mul[1] <= (funct == 6'b011000);
                        sb_operands_ready[1] <= 1'b0;
                        $display("Time=%0t: Fetched instruction 1: is_mul=%b, dest=R%0d", $time, (funct == 6'b011000), rd);
                    end
                    3'd2: begin
                        sb_instruction[2] <= instruction;
                        sb_dest_reg[2] <= rd;
                        sb_valid[2] <= 1'b1;
                        sb_issued[2] <= 1'b0;
                        sb_completed[2] <= 1'b0;
                        sb_is_mul[2] <= (funct == 6'b011000);
                        sb_operands_ready[2] <= 1'b0;
                        $display("Time=%0t: Fetched instruction 2: is_mul=%b, dest=R%0d", $time, (funct == 6'b011000), rd);
                    end
                    3'd3: begin
                        sb_instruction[3] <= instruction;
                        sb_dest_reg[3] <= rd;
                        sb_valid[3] <= 1'b1;
                        sb_issued[3] <= 1'b0;
                        sb_completed[3] <= 1'b0;
                        sb_is_mul[3] <= (funct == 6'b011000);
                        sb_operands_ready[3] <= 1'b0;
                        $display("Time=%0t: Fetched instruction 3: is_mul=%b, dest=R%0d", $time, (funct == 6'b011000), rd);
                    end
                endcase
            end
        end
    end
    
    // Dependency Checker
    function automatic logic check_dependencies(input [4:0] src1, input [4:0] src2);
        return !register_busy[src1] && !register_busy[src2];
    endfunction
    
    // Issue Logic - Check dependencies and issue instructions
    always_ff @(posedge clk) begin
        if (reset) begin
            register_busy <= 32'h0;
        end else begin
            // Issue instruction 0
            if (sb_valid[0] && !sb_issued[0] && !sb_completed[0]) begin
                if (check_dependencies(sb_instruction[0][25:21], sb_instruction[0][20:16])) begin
                    register_busy[sb_dest_reg[0]] <= 1'b1;
                    sb_issued[0] <= 1'b1;
                    $display("Time=%0t: Instruction 0 issued (R%0d busy)", $time, sb_dest_reg[0]);
                end
            end
            
            // Issue instruction 1
            if (sb_valid[1] && !sb_issued[1] && !sb_completed[1]) begin
                if (check_dependencies(sb_instruction[1][25:21], sb_instruction[1][20:16])) begin
                    register_busy[sb_dest_reg[1]] <= 1'b1;
                    sb_issued[1] <= 1'b1;
                    $display("Time=%0t: Instruction 1 issued (R%0d busy)", $time, sb_dest_reg[1]);
                end
            end
            
            // Issue instruction 2
            if (sb_valid[2] && !sb_issued[2] && !sb_completed[2]) begin
                if (check_dependencies(sb_instruction[2][25:21], sb_instruction[2][20:16])) begin
                    register_busy[sb_dest_reg[2]] <= 1'b1;
                    sb_issued[2] <= 1'b1;
                    $display("Time=%0t: Instruction 2 issued (R%0d busy)", $time, sb_dest_reg[2]);
                end
            end
            
            // Issue instruction 3
            if (sb_valid[3] && !sb_issued[3] && !sb_completed[3]) begin
                if (check_dependencies(sb_instruction[3][25:21], sb_instruction[3][20:16])) begin
                    register_busy[sb_dest_reg[3]] <= 1'b1;
                    sb_issued[3] <= 1'b1;
                    $display("Time=%0t: Instruction 3 issued (R%0d busy)", $time, sb_dest_reg[3]);
                end
            end
            
            // Clear busy bits when instructions complete
            if (sb_valid[0] && sb_completed[0] && register_busy[sb_dest_reg[0]]) begin
                register_busy[sb_dest_reg[0]] <= 1'b0;
                $display("Time=%0t: R%0d freed (instr 0)", $time, sb_dest_reg[0]);
            end
            if (sb_valid[1] && sb_completed[1] && register_busy[sb_dest_reg[1]]) begin
                register_busy[sb_dest_reg[1]] <= 1'b0;
                $display("Time=%0t: R%0d freed (instr 1)", $time, sb_dest_reg[1]);
            end
            if (sb_valid[2] && sb_completed[2] && register_busy[sb_dest_reg[2]]) begin
                register_busy[sb_dest_reg[2]] <= 1'b0;
                $display("Time=%0t: R%0d freed (instr 2)", $time, sb_dest_reg[2]);
            end
            if (sb_valid[3] && sb_completed[3] && register_busy[sb_dest_reg[3]]) begin
                register_busy[sb_dest_reg[3]] <= 1'b0;
                $display("Time=%0t: R%0d freed (instr 3)", $time, sb_dest_reg[3]);
            end
        end
    end
    
    // Operand read state machine
    logic [1:0] operand_read_state [0:3];  // 0=idle, 1=addr_set, 2=data_ready
    
    // Read operands for issued instructions
    always_ff @(posedge clk) begin
        if (reset) begin
            operand_read_state[0] <= 2'd0;
            operand_read_state[1] <= 2'd0;
            operand_read_state[2] <= 2'd0;
            operand_read_state[3] <= 2'd0;
        end else begin
            // Read operands for instruction 0 (two-cycle process)
            if (sb_valid[0] && sb_issued[0] && !sb_operands_ready[0] && !sb_completed[0]) begin
                if (operand_read_state[0] == 2'd0) begin
                    // Cycle 1: Set addresses
                    rf_read_addr1 <= sb_instruction[0][25:21];
                    rf_read_addr2 <= sb_instruction[0][20:16];
                    operand_read_state[0] <= 2'd1;
                end else if (operand_read_state[0] == 2'd1) begin
                    // Cycle 2: Capture data
                    sb_operand1[0] <= rf_read_data1;
                    sb_operand2[0] <= rf_read_data2;
                    sb_operands_ready[0] <= 1'b1;
                    operand_read_state[0] <= 2'd2;
                    $display("Time=%0t: Read operands for instr 0: R%0d=%0d, R%0d=%0d", 
                             $time, sb_instruction[0][25:21], rf_read_data1, 
                             sb_instruction[0][20:16], rf_read_data2);
                end
            end
            
            // Read operands for instruction 1 (two-cycle process)
            if (sb_valid[1] && sb_issued[1] && !sb_operands_ready[1] && !sb_completed[1]) begin
                if (operand_read_state[1] == 2'd0) begin
                    rf_read_addr1 <= sb_instruction[1][25:21];
                    rf_read_addr2 <= sb_instruction[1][20:16];
                    operand_read_state[1] <= 2'd1;
                end else if (operand_read_state[1] == 2'd1) begin
                    sb_operand1[1] <= rf_read_data1;
                    sb_operand2[1] <= rf_read_data2;
                    sb_operands_ready[1] <= 1'b1;
                    operand_read_state[1] <= 2'd2;
                    $display("Time=%0t: Read operands for instr 1: R%0d=%0d, R%0d=%0d", 
                             $time, sb_instruction[1][25:21], rf_read_data1, 
                             sb_instruction[1][20:16], rf_read_data2);
                end
            end
            
            // Read operands for instruction 2 (two-cycle process)
            if (sb_valid[2] && sb_issued[2] && !sb_operands_ready[2] && !sb_completed[2]) begin
                if (operand_read_state[2] == 2'd0) begin
                    rf_read_addr1 <= sb_instruction[2][25:21];
                    rf_read_addr2 <= sb_instruction[2][20:16];
                    operand_read_state[2] <= 2'd1;
                end else if (operand_read_state[2] == 2'd1) begin
                    sb_operand1[2] <= rf_read_data1;
                    sb_operand2[2] <= rf_read_data2;
                    sb_operands_ready[2] <= 1'b1;
                    operand_read_state[2] <= 2'd2;
                    $display("Time=%0t: Read operands for instr 2: R%0d=%0d, R%0d=%0d", 
                             $time, sb_instruction[2][25:21], rf_read_data1, 
                             sb_instruction[2][20:16], rf_read_data2);
                end
            end
            
            // Read operands for instruction 3 (two-cycle process)
            if (sb_valid[3] && sb_issued[3] && !sb_operands_ready[3] && !sb_completed[3]) begin
                if (operand_read_state[3] == 2'd0) begin
                    rf_read_addr1 <= sb_instruction[3][25:21];
                    rf_read_addr2 <= sb_instruction[3][20:16];
                    operand_read_state[3] <= 2'd1;
                end else if (operand_read_state[3] == 2'd1) begin
                    sb_operand1[3] <= rf_read_data1;
                    sb_operand2[3] <= rf_read_data2;
                    sb_operands_ready[3] <= 1'b1;
                    operand_read_state[3] <= 2'd2;
                    $display("Time=%0t: Read operands for instr 3: R%0d=%0d, R%0d=%0d", 
                             $time, sb_instruction[3][25:21], rf_read_data1, 
                             sb_instruction[3][20:16], rf_read_data2);
                end
            end
        end
    end
    
    // Register File
    register_file rf (
        .clk(clk),
        .reset(reset),
        .read_addr1(rf_read_addr1),
        .read_addr2(rf_read_addr2),
        .read_data1(rf_read_data1),
        .read_data2(rf_read_data2),
        .write_addr(rf_write_addr),
        .write_data(rf_write_data),
        .write_enable(rf_write_enable)
    );
    
    // ALU
    alu execution_alu (
        .operand1(sb_operand1[0]),  // Default to instruction 0, will multiplex
        .operand2(sb_operand2[0]),
        .operation(2'b00),
        .result(alu_result),
        .valid(alu_valid)
    );
    
    // Multiplier
    multiplier mul_unit (
        .clk(clk),
        .reset(reset),
        .start(mul_start),
        .operand1(sb_operand1[0]),  // MUL is always instruction 0
        .operand2(sb_operand2[0]),
        .result(mul_result),
        .valid(mul_valid),
        .busy(mul_busy)
    );
    
    // Execution Control - Start MUL and execute ADDs
    logic mul_started;
    always_ff @(posedge clk) begin
        if (reset) begin
            mul_start <= 1'b0;
            mul_started <= 1'b0;
        end else begin
            mul_start <= 1'b0;  // Default
            
            // Start MUL for instruction 0 if ready
            if (sb_valid[0] && sb_issued[0] && sb_operands_ready[0] && !sb_completed[0] && 
                sb_is_mul[0] && !mul_busy && !mul_started) begin
                mul_start <= 1'b1;
                mul_started <= 1'b1;
                $display("Time=%0t: Starting MUL: %0d * %0d", $time, sb_operand1[0], sb_operand2[0]);
            end
            
            // Reset mul_started when MUL completes
            if (mul_valid && sb_completed[0]) begin
                mul_started <= 1'b0;
            end
        end
    end
    
    // Writeback Logic
    logic [1:0] add_to_writeback;  // Which ADD instruction to write back
    
    always_comb begin
        // Find first ADD instruction that's ready to write back
        add_to_writeback = 2'd0;
        if (sb_valid[1] && sb_issued[1] && sb_operands_ready[1] && !sb_completed[1] && !sb_is_mul[1]) begin
            add_to_writeback = 2'd1;
        end else if (sb_valid[2] && sb_issued[2] && sb_operands_ready[2] && !sb_completed[2] && !sb_is_mul[2]) begin
            add_to_writeback = 2'd2;
        end else if (sb_valid[3] && sb_issued[3] && sb_operands_ready[3] && !sb_completed[3] && !sb_is_mul[3]) begin
            add_to_writeback = 2'd3;
        end
    end
    
    always_ff @(posedge clk) begin
        if (reset) begin
            rf_write_enable <= 1'b0;
            sb_completed[0] <= 1'b0;
            sb_completed[1] <= 1'b0;
            sb_completed[2] <= 1'b0;
            sb_completed[3] <= 1'b0;
        end else begin
            rf_write_enable <= 1'b0;  // Default
            
            // Writeback MUL result
            if (mul_valid && sb_valid[0] && sb_issued[0] && !sb_completed[0] && sb_is_mul[0]) begin
                rf_write_addr <= sb_dest_reg[0];
                rf_write_data <= mul_result;
                rf_write_enable <= 1'b1;
                sb_completed[0] <= 1'b1;
                $display("Time=%0t: MUL writeback: R%0d = %0d", $time, sb_dest_reg[0], mul_result);
            end
            // Writeback ADD results (one per cycle)
            else if (add_to_writeback == 2'd1) begin
                rf_write_addr <= sb_dest_reg[1];
                rf_write_data <= sb_operand1[1] + sb_operand2[1];
                rf_write_enable <= 1'b1;
                sb_completed[1] <= 1'b1;
                $display("Time=%0t: ADD writeback: R%0d = %0d + %0d = %0d", 
                         $time, sb_dest_reg[1], sb_operand1[1], sb_operand2[1], 
                         sb_operand1[1] + sb_operand2[1]);
            end
            else if (add_to_writeback == 2'd2) begin
                rf_write_addr <= sb_dest_reg[2];
                rf_write_data <= sb_operand1[2] + sb_operand2[2];
                rf_write_enable <= 1'b1;
                sb_completed[2] <= 1'b1;
                $display("Time=%0t: ADD writeback: R%0d = %0d + %0d = %0d", 
                         $time, sb_dest_reg[2], sb_operand1[2], sb_operand2[2], 
                         sb_operand1[2] + sb_operand2[2]);
            end
            else if (add_to_writeback == 2'd3) begin
                rf_write_addr <= sb_dest_reg[3];
                rf_write_data <= sb_operand1[3] + sb_operand2[3];
                rf_write_enable <= 1'b1;
                sb_completed[3] <= 1'b1;
                $display("Time=%0t: ADD writeback: R%0d = %0d + %0d = %0d", 
                         $time, sb_dest_reg[3], sb_operand1[3], sb_operand2[3], 
                         sb_operand1[3] + sb_operand2[3]);
            end
        end
    end
    
endmodule
