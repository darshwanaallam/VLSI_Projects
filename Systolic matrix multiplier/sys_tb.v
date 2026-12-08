`timescale 1ns / 1ps

module sys_tb;

    reg clk;
    reg rst;
    reg start;
    reg [31:0] A;
    reg [31:0] B;

    wire [71:0] C;
    wire done;

    reg [71:0] expected_C;

    integer test_count;

    // DUT instantiation
    sys uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .A(A),
        .B(B),
        .C(C),
        .done(done)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
    $dumpfile("sys.vcd");
    $dumpvars(0, sys_tb);
    end

    // Task to apply test vectors
    task run_test;
        input [31:0] matrix_A;
        input [31:0] matrix_B;
        input [71:0] expected_result;

        begin
            @(negedge clk);
            A = matrix_A;
            B = matrix_B;
            expected_C = expected_result;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            // Wait for computation to complete
            wait(done == 1'b1);
            #1;

            test_count = test_count + 1;

            $display("--------------------------------------");
            $display("TEST CASE       : %0d", test_count);
            $display("MATRIX A        : %h", A);
            $display("MATRIX B        : %h", B);
            $display("EXPECTED C      : %h", expected_C);
            $display("ACTUAL C        : %h", C);
            $display("C00              : %0d", C[71:54]);
            $display("C01              : %0d", C[53:36]);
            $display("C10              : %0d", C[35:18]);
            $display("C11              : %0d", C[17:0]);

            if (C === expected_C) begin
                $display("RESULT          : PASS");
            end
            else begin
                $display("RESULT          : FAIL");
                $display("ERROR: Output mismatch!");
            end

            $display("--------------------------------------");

            @(negedge clk);
        end
    endtask

    // Main test sequence
    initial begin

        rst = 1'b1;
        start = 1'b0;
        A = 32'd0;
        B = 32'd0;
        expected_C = 72'd0;
        test_count = 0;

        // Apply reset
        repeat(2) @(negedge clk);
        rst = 1'b0;

        // TEST CASE 1
        // A = [1  2]    B = [5  6]
        //     [3  4]        [7  8]
        //
        // C = [19  22]
        //     [43  50]

        run_test(
            32'h01020304,
            32'h05060708,
            {18'd19, 18'd22, 18'd43, 18'd50}
        );

        // TEST CASE 2
        // A = [2  3]    B = [4  5]
        //     [6  7]        [8  9]
        //
        // C = [32  37]
        //     [80  93]

        run_test(
            32'h02030607,
            32'h04050809,
            {18'd32, 18'd37, 18'd80, 18'd93}
        );

        // TEST CASE 3
        // A = [10  20]    B = [2  3]
        //     [30  40]        [4  5]
        //
        // C = [100  130]
        //     [220  290]

        run_test(
            32'h0A141E28,
            32'h02030405,
            {18'd100, 18'd130, 18'd220, 18'd290}
        );

        $display("");
        $display("======================================");
        $display("ALL TEST CASES COMPLETED");
        $display("TOTAL TESTS : %0d", test_count);
        $display("======================================");

        $finish;

    end

endmodule
