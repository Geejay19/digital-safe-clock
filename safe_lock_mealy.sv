module safe_lock_mealy (
    input logic clk, rst, ser_data, ser_valid,
    output logic output_valid, Output
);
    typedef enum {IDLE, STATE_A, STATE_B, STATE_C} state_t;
    state_t current_state, next_state;

    // Sequential logic (state update)
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
        end
    end

    // Combinational logic (next state and outputs)
    always_comb begin
        // Default values
        next_state = current_state;
        output_valid = 1'b0;
        Output = 1'b0;

        case (current_state)
            IDLE: begin
                if (ser_valid) begin
                    if (ser_data == 1'b1) begin
                        next_state = STATE_A;  // Correct first bit
                    end else begin
                        output_valid = 1'b1; // Error detected
                        Output = 1'b0;
                        next_state = IDLE;   // Reset immediately
                    end
                end
            end

            STATE_A: begin
                if (ser_valid) begin
                    if (ser_data == 1'b0) begin
                        next_state = STATE_B;  // Correct second bit
                    end else begin
                        output_valid = 1'b1; // Error detected
                        Output = 1'b0;
                        next_state = IDLE;   // Reset immediately
                    end
                end
            end

            STATE_B: begin
                if (ser_valid) begin
                    if (ser_data == 1'b1) begin
                        next_state = STATE_C;  // Correct third bit
                    end else begin
                        output_valid = 1'b1; // Error detected
                        Output = 1'b0;
                        next_state = IDLE;   // Reset immediately
                    end
                end
            end

            STATE_C: begin
                if (ser_valid) begin
                    if (ser_data == 1'b1) begin
                        output_valid = 1'b1; // Correct fourth bit
                        Output = 1'b1;      // Unlock safe
                        next_state = IDLE;   // Reset
                    end else begin
                        output_valid = 1'b1; // Error detected
                        Output = 1'b0;
                        next_state = IDLE;   // Reset
                    end
                end
            end
        endcase
    end
endmodule