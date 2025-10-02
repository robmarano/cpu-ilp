// register_file.sv - Dual-port Register File for ILP Processor
// Supports simultaneous reads and writes for parallel instruction execution

`timescale 1ns/1ps

module register_file (
    input  logic        clk,
    input  logic        reset,
    input  logic [4:0]  read_addr1,    // First read port address
    input  logic [4:0]  read_addr2,    // Second read port address
    output logic [31:0] read_data1,    // First read port data
    output logic [31:0] read_data2,    // Second read port data
    input  logic [4:0]  write_addr,    // Write port address
    input  logic [31:0] write_data,    // Write port data
    input  logic        write_enable   // Write enable signal
);

    // 32 general-purpose registers
    logic [31:0] registers [0:31];
    
    // Initialize registers with test values
    always_ff @(posedge clk) begin
        if (reset) begin
            // Initialize all registers to 0
            for (int i = 0; i < 32; i++) begin
                registers[i] <= 32'h0;
            end
            // Set up initial values for the test program
            // R1 = 2, R2 = 3, R5 = 4, R7 = 5
            registers[1] <= 32'd2;   // R1
            registers[2] <= 32'd3;   // R2
            registers[5] <= 32'd4;   // R5
            registers[7] <= 32'd5;   // R7
        end else if (write_enable && write_addr != 5'd0) begin
            // Write to register (R0 is always 0)
            registers[write_addr] <= write_data;
            
            // Debug output
            $display("Time=%0t: Writing R%0d = %0d (0x%h)", 
                     $time, write_addr, write_data, write_data);
        end
    end
    
    // Asynchronous read ports (combinational)
    // Implement forwarding: if reading the register being written, get the new value
    always_comb begin
        if (read_addr1 == 5'd0)
            read_data1 = 32'h0;  // R0 is always 0
        else if (write_enable && read_addr1 == write_addr)
            read_data1 = write_data;  // Forward write data
        else
            read_data1 = registers[read_addr1];
    end
    
    always_comb begin
        if (read_addr2 == 5'd0)
            read_data2 = 32'h0;  // R0 is always 0
        else if (write_enable && read_addr2 == write_addr)
            read_data2 = write_data;  // Forward write data
        else
            read_data2 = registers[read_addr2];
    end
    
endmodule
