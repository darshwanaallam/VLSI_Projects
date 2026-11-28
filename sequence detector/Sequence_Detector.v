module Sequence_Detector (
    input  wire clk,
    input  wire reset,
    input  wire data_in,
    output reg  sequence_detected
);

    // State encoding
    parameter S0 = 3'b000;
    parameter S1 = 3'b001;
    parameter S2 = 3'b010;
    parameter S3 = 3'b011;

    reg [2:0] current_state;
    reg [2:0] next_state;

    // Sequential block
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    // Combinational block
    always @(*)
    begin
        // Default values
        next_state = S0;
        sequence_detected = 1'b0;

        case (current_state)

            // Initial state
            S0:
            begin
                if (data_in == 1'b0)
                    next_state = S0;
                else
                    next_state = S1;
            end

            // Received '1'
            S1:
            begin
                if (data_in == 1'b0)
                    next_state = S2;
                else
                    next_state = S1;
            end

            // Received '10'
            S2:
            begin
                if (data_in == 1'b0)
                    next_state = S0;
                else
                    next_state = S3;
            end

            // Received '101'
            S3:
            begin
                if (data_in == 1'b0)
                begin
                    next_state = S2;
                end
                else
                begin
                    next_state = S1;
                    sequence_detected = 1'b1;
                end
            end

            // Default
            default:
            begin
                next_state = S0;
                sequence_detected = 1'b0;
            end

        endcase
    end

endmodule