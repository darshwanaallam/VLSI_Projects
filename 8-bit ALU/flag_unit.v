
module flag_unit(
    input [7:0] y,
    input carry_in,
    input overflow_in,
    output carry,
    output zero,
    output overflow,
    output negative
);

assign carry    = carry_in;
assign zero     = (y == 8'b00000000);
assign overflow = overflow_in;
assign negative = y[7];

endmodule
