
`timescale 1ns/1ps

module fifo_tb;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [63:0] din;

    wire [63:0] dout;
    wire full;
    wire empty;

    // Reference queue
    reg [63:0] expected [0:63];

    integer head;
    integer tail;
    integer errors;
    integer i;

    reg [63:0] last_dout;

    // DUT
    fifo uut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Write task
    task write_data(input [63:0] data);
    begin
        @(negedge clk);

        if (full) begin
            $display("ERROR: FIFO is full!");
            errors = errors + 1;
        end
        else begin
            wr_en = 1;
            rd_en = 0;
            din = data;

            @(posedge clk);
            #1;

            expected[tail] = data;
            tail = tail + 1;

            $display("WRITE: %h", data);
        end

        wr_en = 0;
    end
    endtask

    // Read task
    task read_data;
        reg [63:0] temp;
    begin
        @(negedge clk);

        if (empty) begin
            $display("ERROR: FIFO is empty!");
            errors = errors + 1;
        end
        else begin
            wr_en = 0;
            rd_en = 1;

            temp = expected[head];

            @(posedge clk);
            #1;

            if (dout === temp) begin
                $display("PASS: Expected=%h Actual=%h",
                         temp, dout);
            end
            else begin
                $display("FAIL: Expected=%h Actual=%h",
                         temp, dout);
                errors = errors + 1;
            end

            head = head + 1;
        end

        rd_en = 0;
    end
    endtask

    // Simultaneous read and write
    task simultaneous_operation(input [63:0] data);
        reg [63:0] temp;
    begin
        @(negedge clk);

        if (empty || full) begin
            $display("ERROR: Invalid simultaneous operation");
            errors = errors + 1;
        end
        else begin
            temp = expected[head];

            wr_en = 1;
            rd_en = 1;
            din = data;

            @(posedge clk);
            #1;

            if (dout === temp) begin
                $display("PASS: Simultaneous Read=%h", dout);
            end
            else begin
                $display("FAIL: Expected=%h Actual=%h",
                         temp, dout);
                errors = errors + 1;
            end

            head = head + 1;
            expected[tail] = data;
            tail = tail + 1;
        end

        wr_en = 0;
        rd_en = 0;
    end
    endtask

    initial begin

        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);

        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        din = 0;

        head = 0;
        tail = 0;
        errors = 0;

        // Reset
        repeat(2) @(posedge clk);
        #1;
        rst = 0;

        $display("\n--- BASIC WRITE AND READ TEST ---");

        write_data(64'h1111111111111111);
        write_data(64'h2222222222222222);
        write_data(64'h3333333333333333);

        read_data();
        read_data();
        read_data();

        // Check empty
        if (empty)
            $display("PASS: FIFO EMPTY FLAG");
        else begin
            $display("FAIL: EMPTY FLAG");
            errors = errors + 1;
        end

        $display("\n--- SIMULTANEOUS READ/WRITE TEST ---");

        write_data(64'hAAAAAAAAAAAAAAAA);
        write_data(64'hBBBBBBBBBBBBBBBB);

        simultaneous_operation(64'hCCCCCCCCCCCCCCCC);

        read_data();
        read_data();

        $display("\n--- FULL FIFO TEST ---");

        for (i = 0; i < 32; i = i + 1)
            write_data(i + 100);

        if (full)
            $display("PASS: FIFO FULL FLAG");
        else begin
            $display("FAIL: FULL FLAG");
            errors = errors + 1;
        end

        // Attempt overflow
        @(negedge clk);
        wr_en = 1;
        din = 64'hFFFFFFFFFFFFFFFF;

        @(posedge clk);
        #1;

        if (full)
            $display("PASS: OVERFLOW PROTECTION");
        else begin
            $display("FAIL: OVERFLOW PROTECTION");
            errors = errors + 1;
        end

        wr_en = 0;

        // Read all 32 entries
        for (i = 0; i < 32; i = i + 1)
            read_data();

        // Check empty again
        if (empty)
            $display("PASS: FIFO EMPTY AFTER READING");
        else begin
            $display("FAIL: FIFO EMPTY CHECK");
            errors = errors + 1;
        end

        // Attempt underflow
        last_dout = dout;

        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;

        if (dout === last_dout && empty)
            $display("PASS: UNDERFLOW PROTECTION");
        else begin
            $display("FAIL: UNDERFLOW PROTECTION");
            errors = errors + 1;
        end

        rd_en = 0;

        // Final result
        $display("\n==============================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TEST FAILED! Errors = %0d", errors);

        $display("==============================");

        #20;
        $finish;

    end

endmodule
