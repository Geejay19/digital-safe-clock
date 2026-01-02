`timescale 1ns/1ps

module safe_lock_moore_tb();
    logic clk, rst;
    logic ser_data, ser_valid;
    logic output_valid, Output;

    localparam CLK_PERIOD = 10;

    // Clock generation 
    initial forever
     #(CLK_PERIOD/2)
     clk <= ~clk;
    
    // Instantiate the Moore FSM
    safe_lock_moore dut (
        .clk(clk),
        .rst(rst),
        .ser_data(ser_data),
        .ser_valid(ser_valid),
        .output_valid(output_valid),
        .Output(Output)
    );
    
      
    initial begin

        $dumpfile("dump.vcd");
        $dumpvars;

        // Initialize signals
        clk = 0;
        rst = 1;
        ser_data = 0;
        ser_valid = 0;
        
        // Release reset after 20ns
        #20 rst = 0;
        
        // -------------------------------------------
        // Test Case 1: Correct sequence (1011)
        // -------------------------------------------
        $display("\n[TEST CASE 1] Correct code (1011)");
        // Bit 1: '1'
        ser_data = 1;
        ser_valid = 1;
        #10; // Wait for clock edge
        ser_valid = 0;
        #10; // Check state transition
        
        // Bit 2: '0'
        ser_data = 0;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        // Bit 3: '1'
        ser_data = 1;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        // Bit 4: '1'
        ser_data = 1;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        // Verify outputs
        if (output_valid && Output) 
            $display("TEST 1 PASS: Safe unlocked!");
        else
            $display("TEST 1 FAIL");
        
        // Wait for FSM to reset to IDLE
        #20;
        
        // -------------------------------------------
        // Test Case 2: First bit wrong (0xxx)
        // -------------------------------------------
        $display("\n[TEST CASE 2] First bit wrong (0xxx)");
        ser_data = 0; // Incorrect first bit
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        if (output_valid && !Output)
            $display("TEST 2 PASS: Incorrect code detected");
        else
            $display("TEST 2 FAIL");
        
        #20;
        
        // -------------------------------------------
        // Test Case 3: Second bit wrong (11xx)
        // -------------------------------------------
        $display("\n[TEST CASE 3] Second bit wrong (11xx)");
        // Bit 1: '1' (correct)
        ser_data = 1;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        // Bit 2: '1' (wrong)
        ser_data = 1;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        if (output_valid && !Output)
            $display("TEST 3 PASS: Incorrect code detected");
        else
            $display("TEST 3 FAIL");
        
        #20;
        
        // -------------------------------------------
        // Test Case 4: Fourth bit wrong (1010)
        // -------------------------------------------
        $display("\n[TEST CASE 4] Fourth bit wrong (1010)");
        // Bits 1-3: '1', '0', '1'
        ser_data = 1; ser_valid = 1; #10; ser_valid = 0; #10;
        ser_data = 0; ser_valid = 1; #10; ser_valid = 0; #10;
        ser_data = 1; ser_valid = 1; #10; ser_valid = 0; #10;
        
        // Bit 4: '0' (wrong)
        ser_data = 0;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        if (output_valid && !Output)
            $display("TEST 4 PASS: Incorrect code detected");
        else
            $display("TEST 4 FAIL");
        
        #20;
        
        // -------------------------------------------
        // Test Case 5: ser_valid=0 mid-sequence (1,0, ...)
        // -------------------------------------------
        $display("\n[TEST CASE 5] ser_valid=0 mid-sequence");
        // Bit 1: '1' (correct)
        ser_data = 1;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        // Bit 2: '0' (correct)
        ser_data = 0;
        ser_valid = 1;
        #10;
        ser_valid = 0;
        #10;
        
        // Bit 3: '1' (valid=0)
        ser_data = 1;
        ser_valid = 0; // Invalid input
        #10;
        
        // Verify FSM stays in STATE_B
        if (dut.current_state == dut.STATE_B && !output_valid)
            $display("TEST 5 PASS: FSM paused");
        else
            $display("TEST 5 FAIL");
        
        #20;
        $finish;
    end
endmodule