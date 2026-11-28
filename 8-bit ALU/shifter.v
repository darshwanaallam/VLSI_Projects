
module shifter(
    input  [7:0] a,
    input        left,
    output [7:0] y,
    output       carry
);

assign y = left ? (a << 1) : (a >> 1);

assign carry = left ? a[7] : a[0];

endmodule
