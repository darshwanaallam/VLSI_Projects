`timescale 1ns/1ps

module Sequence_Detector_tb;

    reg clk;
    reg reset;
    reg data_in;

    wire sequence_detected;

    // Instantiate the sequence detector
    Sequence_Detector uut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .sequence_detected(sequence_detected)
    );

    // Clock generation
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Apply test inputs
    initial begin

        // Initialize
        reset = 1'b1;
        data_in = 1'b0;

        // Reset
        #12;
        reset = 1'b0;

        // Input sequence: 110101101
        #8  data_in = 1'b1;
        #10 data_in = 1'b1;
        #10 data_in = 1'b0;
        #10 data_in = 1'b1;
        #10 data_in = 1'b0;
        #10 data_in = 1'b1;
        #10 data_in = 1'b1;
        #10 data_in = 1'b0;
        #10 data_in = 1'b1;

        #20;

        $finish;
    end

    // Monitor output
    initial begin
        $monitor("Time = %0t | Reset = %b | Data_in = %b | State = %b | Detected = %b",
                 $time, reset, data_in, uut.current_state,
                 sequence_detected);
    end

    // Generate waveform
    initial begin
        $dumpfile("sequence_detector.vcd");
        $dumpvars(0, Sequence_Detector_tb);
    end

endmodule