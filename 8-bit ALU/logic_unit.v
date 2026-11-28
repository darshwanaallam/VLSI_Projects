
module logic_unit(
    input  [7:0] a,
    input  [7:0] b,
    input  [3:0] s,
    output reg [7:0] y
);

always @(*) begin
    case(s)
        4'b0010: y = a & b;
        4'b0011: y = a | b;
        4'b0100: y = a ^ b;
        4'b0101: y = ~(a ^ b);
        4'b0110: y = ~(a & b);
        4'b0111: y = ~(a | b);
        4'b1000: y = ~a;
        4'b1001: y = ~b;
        default: y = 8'b00000000;
    endcase
end

endmodule
