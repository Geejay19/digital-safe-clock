module tb_system;
    logic clk, rst;
    logic [3:0] passcode;
    logic passcode_valid;
    logic Output;
    
    digital_safe_lock dut (.*);
    
    always #5 clk = ~clk;
    
    initial begin
        clk = 0; rst = 1; passcode = 4'b0; passcode_valid = 0;
        #20 rst = 0;
        
        // Test correct passcode 1011
        #10 passcode = 4'b1011; passcode_valid = 1;
        wait(passcode_valid && !par_ready); // Wait for P2S to start
        passcode_valid = 0;
        wait(Output == 1);
        
        // Test incorrect passcode 1001
        #50 passcode = 4'b1001; passcode_valid = 1;
        wait(passcode_valid && !par_ready);
        passcode_valid = 0;
        wait(par_ready == 1);
        
        #100 $finish;
    end
endmodule