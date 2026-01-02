module digital_safe_lock #(N = 4) (
    input logic clk,
    input logic rst,
    input logic [N-1:0] password, //equal to par_data
    input logic password_valid, // equal to par_valid
    output logic Output, output_valid, par_ready
);
    logic ser_data, ser_valid, ser_ready;
        
    par2ser p2s (.N(N))(
        .clk(clk),
        .rstn(~rst), //changing the active high reset to active low reset
        .par_data(password),
        .par_valid(password_valid),
        .par_ready(par_ready),
        .ser_data(ser_data),
        .ser_valid(ser_valid),
        .ser_ready(ser_ready)
    );
    
    safe_lock_moore fsm (
        .clk(clk),
        .rst(rst),
        .ser_data(ser_data),
        .ser_valid(ser_valid),
        .Output(Output)
    );
    
    assign ser_ready = 1'b1; // Always ready to receive
endmodule