module alu(
    input  [7:0] a,
    input  [7:0] b,
    input  [3:0] s,

    output reg [7:0] y,

    output carry,
    output zero,
    output overflow,
    output negative
);

wire [7:0] arith_y;
wire [7:0] logic_y;
wire [7:0] shift_y;

wire arith_carry;
wire arith_overflow;
wire shift_carry;

reg [7:0] arith_a;
reg [7:0] arith_b;
reg       sub;

wire final_carry;
wire final_overflow;

// Arithmetic input selection
always @(*) begin
    arith_a = a;
    arith_b = b;
    sub = 1'b0;

    case(s)
        4'b0000: begin
            arith_a = a;
            arith_b = b;
        end

        4'b0001: begin
            arith_a = a;
            arith_b = b;
            sub = 1'b1;
        end

        4'b1010: begin
            arith_a = a;
            arith_b = 8'b00000001;
        end

        4'b1011: begin
            arith_a = a;
            arith_b = 8'b11111111;
        end

        4'b1100: begin
            arith_a = b;
            arith_b = 8'b00000001;
        end

        4'b1101: begin
            arith_a = b;
            arith_b = 8'b11111111;
        end

        default: begin
            arith_a = a;
            arith_b = b;
        end
    endcase
end

// Arithmetic unit
adder_subtractor AS(
    .a(arith_a),
    .b(arith_b),
    .sub(sub),
    .y(arith_y),
    .carry(arith_carry),
    .overflow(arith_overflow)
);

// Logic unit
logic_unit LU(
    .a(a),
    .b(b),
    .s(s),
    .y(logic_y)
);

// Shifter
shifter SH(
    .a(a),
    .left(s == 4'b1110),
    .y(shift_y),
    .carry(shift_carry)
);

// Output selection
always @(*) begin
    case(s)

        4'b0000,
        4'b0001,
        4'b1010,
        4'b1011,
        4'b1100,
        4'b1101: y = arith_y;

        4'b0010,
        4'b0011,
        4'b0100,
        4'b0101,
        4'b0110,
        4'b0111,
        4'b1000,
        4'b1001: y = logic_y;

        4'b1110: y = shift_y;
        4'b1111: y = shift_y;

        default: y = 8'b00000000;

    endcase
end

assign final_carry =
    (s == 4'b0000 || s == 4'b0001 ||
     s == 4'b1010 || s == 4'b1011 ||
     s == 4'b1100 || s == 4'b1101)
    ? arith_carry :
    ((s == 4'b1110 || s == 4'b1111)
    ? shift_carry : 1'b0);

assign final_overflow =
    (s == 4'b0000 || s == 4'b0001 ||
     s == 4'b1010 || s == 4'b1011 ||
     s == 4'b1100 || s == 4'b1101)
    ? arith_overflow : 1'b0;

// Flag unit
flag_unit FU(
    .y(y),
    .carry_in(final_carry),
    .overflow_in(final_overflow),
    .carry(carry),
    .zero(zero),
    .overflow(overflow),
    .negative(negative)
);

endmodule



