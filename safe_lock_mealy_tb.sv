`timescale 1ns/1ps

module safe_lock_mealy_tb();
    logic clk = 0, rst;
    logic ser_data, ser_valid;
    logic output_valid, Output;

    localparam CLK_PERIOD = 10;

    // Clock generation
    initial forever #(CLK_PERIOD/2) clk <= ~clk;
    
    // Instantiate the Mealy FSM
    safe_lock_mealy dut (
        .clk(clk),
        .rst(rst),
        .ser_data(ser_data),
        .ser_valid(ser_valid),
        .output_valid(output_valid),
        .Output(Output)
    );
    
    initial begin
        $dumpfile("mealy_dump.vcd");
        $dumpvars;

        // Initialize signals
        rst = 1;
        ser_data = 0;
        ser_valid = 0;
        
        // Release reset after 20ns
        #10 rst = 0;
        #10
        // -------------------------------------------
        // Test Case 1: Correct sequence (1011)
        // -------------------------------------------
        $display("\n[TEST CASE 1] Correct code (1011)");
        // Apply bits with 1 clock cycle gap between them
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Bit 1
        {ser_data, ser_valid} = {1'b0, 1'b1}; #10;  // Bit 2
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Bit 3
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Bit 4
        ser_valid = 0;  // Release bus
        
        // Verify outputs immediately (Mealy reacts combinational)
        if (output_valid && Output) 
            $display("TEST 1 PASS: Safe unlocked!");
        else
            $display("TEST 1 FAIL");
        
        #20;  // Allow FSM to reset
        
        // -------------------------------------------
        // Test Case 2: First bit wrong (0xxx)
        // -------------------------------------------
        $display("\n[TEST CASE 2] First bit wrong (0xxx)");
        {ser_data, ser_valid} = {1'b0, 1'b1}; #10;  // Wrong first bit
        ser_valid = 0;
        
        // Error should be detected immediately
        if (output_valid && !Output)
            $display("TEST 2 PASS: Incorrect code detected");
        else
            $display("TEST 2 FAIL");
        
        #20;
        
        // -------------------------------------------
        // Test Case 3: Second bit wrong (11xx)
        // -------------------------------------------
        $display("\n[TEST CASE 3] Second bit wrong (11xx)");
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Correct first bit
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Wrong second bit
        ser_valid = 0;
        
        if (output_valid && !Output)
            $display("TEST 3 PASS: Incorrect code detected");
        else
            $display("TEST 3 FAIL");
        
        #20;
        
        // -------------------------------------------
        // Test Case 4: Fourth bit wrong (1010)
        // -------------------------------------------
        $display("\n[TEST CASE 4] Fourth bit wrong (1010)");
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Bit 1
        {ser_data, ser_valid} = {1'b0, 1'b1}; #10;  // Bit 2
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Bit 3
        {ser_data, ser_valid} = {1'b0, 1'b1}; #10;  // Wrong bit 4
        ser_valid = 0;
        
        if (output_valid && !Output)
            $display("TEST 4 PASS: Incorrect code detected");
        else
            $display("TEST 4 FAIL");
        
        #20;
        
        // -------------------------------------------
        // Test Case 5: ser_valid=0 mid-sequence (1,0, ...)
        // -------------------------------------------
        $display("\n[TEST CASE 5] ser_valid=0 mid-sequence");
        {ser_data, ser_valid} = {1'b1, 1'b1}; #10;  // Bit 1
        {ser_data, ser_valid} = {1'b0, 1'b1}; #10;  // Bit 2
        {ser_data, ser_valid} = {1'b1, 1'b0}; #10;  // Valid=0 for bit 3
        
        // Verify FSM remains in STATE_B (if states are exposed)
        // Optional: Add hierarchical reference if states are public
        // if (dut.current_state == dut.STATE_B)
        //   $display("State check passed");
        
        // Verify outputs remain inactive
        if (!output_valid && !Output)
            $display("TEST 5 PASS: FSM paused");
        else
            $display("TEST 5 FAIL");
        
        #20;
        $finish;
    end
endmodule