`timescale 1ns/1ps

module par2ser_tb;

    logic clk = 0, rstn = 0;
    localparam CLK_PERIOD = 10;

    initial forever
     #(CLK_PERIOD/2)
     clk <= ~clk;

    parameter N = 8;
    logic [N-1:0] par_data;
    logic par_valid=0, par_ready,ser_data, ser_valid,ser_ready;

    par2ser #(.N(N)) dut (.*);

    initial begin
     $dumpfile("dump.vcd");
     $dumpvars;
    // 1st test condition
     @(posedge clk); #1 rstn <= 0; 
     @(posedge clk); #1 rstn <= 1;

    //Second test condition
     @(posedge clk) #1 par_data <= 4'd8 ; par_valid <= 0; ser_ready <= 1;

     #(CLK_PERIOD*3)

     // third test condition
     @(posedge clk) #1 par_data <= 4'd13; par_valid <= 1;
     @(posedge clk) #1 par_valid <= 0;
     
     #(CLK_PERIOD*6)
     
     //fourth test condition
     @(posedge clk) #1 par_data <= 4'd5; par_valid <= 1;
     @(posedge clk) #1 par_valid <= 0;

     //fifth test condition
     @(posedge clk) #1 ser_ready <= 0;

     #(CLK_PERIOD*3)

     //sixth test condition
     @(posedge clk) #1 ser_ready <= 1;
     
     #(CLK_PERIOD*6)

     //seventh test condition
    //verify for the unlocking bit pattern
     @(posedge clk) #1 par_data <= 4'b1011; par_valid <= 1;
     @(posedge clk) #1 par_valid <= 0;

     //eight test condition
     @(posedge clk) #1 ser_ready <= 0;

     #(CLK_PERIOD*3)

     //ninth test condition
     @(posedge clk) #1 ser_ready <= 1;

     #(CLK_PERIOD*6)

     //tenth test condition
     @(posedge clk) #1 par_data <= 4'd14; par_valid <= 1;
     @(posedge clk) #1 par_valid <= 0;
     
     #(CLK_PERIOD*10)

     @(posedge clk) #1 ser_ready <= 0;   
    
     #(CLK_PERIOD*3)   

     $finish();
    end
endmodule