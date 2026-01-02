module safe_lock_moore (
    input logic clk, rst, ser_data, ser_valid,
    output logic output_valid, Output
);
    typedef enum {IDLE, STATE_A, STATE_B, STATE_C, STATE_D, INCORRECT} state_t;
    state_t current_state, next_state;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
        end
    end
    
    always_comb begin
        next_state = current_state;
        case (current_state)
            IDLE: if (ser_valid) next_state = (ser_data == 1'b1) ? STATE_A : INCORRECT;
            STATE_A: if (ser_valid) next_state = (ser_data == 1'b0) ? STATE_B : INCORRECT;
            STATE_B: if (ser_valid) next_state = (ser_data == 1'b1) ? STATE_C : INCORRECT;
            STATE_C: if (ser_valid) next_state = (ser_data == 1'b1) ? STATE_D : INCORRECT;
            STATE_D: next_state = IDLE; // Auto-reset after correct code
            INCORRECT: next_state = IDLE; // Auto-reset after incorrect code
        endcase
    end
    
    always_comb begin
        output_valid = (current_state == STATE_D || current_state == INCORRECT); // Valid when in final states
        Output = (current_state == STATE_D); // Unlock signal (1 if correct, 0 if incorrect)
    end
endmodule