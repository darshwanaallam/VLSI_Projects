
module adder_subtractor(
    input  [7:0] a,
    input  [7:0] b,
    input        sub,
    output [7:0] y,
    output       carry,
    output       overflow
);

wire [7:0] b_xor;
wire [8:0] sum;

assign b_xor = b ^ {8{sub}};

// sub=0: A+B
// sub=1: A+(~B)+1 = A-B
assign sum = {1'b0,a} + {1'b0,b_xor} + sub;

assign y = sum[7:0];
assign carry = sum[8];

assign overflow =
    (a[7] ^ b_xor[7]) == 1'b0 &&
    (a[7] ^ y[7]) == 1'b1;

endmodule
