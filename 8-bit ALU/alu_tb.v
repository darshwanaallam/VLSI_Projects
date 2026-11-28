
`timescale 1ns/1ps

module alu_tb;

reg [7:0] a;
reg [7:0] b;
reg [3:0] s;

wire [7:0] y;
wire carry;
wire zero;
wire overflow;
wire negative;

integer i;

alu uut(
    .a(a),
    .b(b),
    .s(s),
    .y(y),
    .carry(carry),
    .zero(zero),
    .overflow(overflow),
    .negative(negative)
);

initial begin

    $dumpfile("alu.vcd");
    $dumpvars(0, alu_tb);

    a = 8'b00001111;
    b = 8'b00000011;

    for(i = 0; i < 16; i = i + 1) begin

        s = i;

        #10;

        $display("a=%b b=%b s=%b y=%b carry=%b zero=%b overflow=%b negative=%b",
                  a, b, s, y, carry, zero, overflow, negative);

    end

    // Additional carry test
    a = 8'b11111111;
    b = 8'b00000001;
    s = 4'b0000;

    #10;

    $display("CARRY TEST: a=%b b=%b y=%b carry=%b zero=%b",
              a, b, y, carry, zero);

    // Additional overflow test
    a = 8'b01111111;
    b = 8'b00000001;
    s = 4'b0000;

    #10;

    $display("OVERFLOW TEST: a=%b b=%b y=%b overflow=%b",
              a, b, y, overflow);

    #10;

    $finish;

end

endmodule

