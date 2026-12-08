// Project 59: 2x2 matrix multiplier using sequential MAC accumulation.
// Matrix entries are unsigned 8-bit. Results are unsigned 18-bit.
// Flattening: A={a00,a01,a10,a11}, B={b00,b01,b10,b11},
// C={c00,c01,c10,c11}; each element occupies 18 bits.
module sys(
    input clk,rst,start,
    input [31:0] A,B,
    output reg [71:0] C,
    output reg done
);
    reg [1:0] state;
    reg [1:0] idx;
    reg [17:0] acc;
    reg [7:0] a0,a1,b0,b1;
    reg [7:0] av0,av1,bv0,bv1;
    reg [17:0] p0,p1;
    localparam IDLE=0, CALC=1, FINISH=2;
    always @(posedge clk) begin
        if(rst) begin state<=IDLE; idx<=0; acc<=0; C<=0; done<=0; end
        else begin
            done<=0;
            case(state)
                IDLE: if(start) begin
                    a0<=A[31:24]; a1<=A[23:16]; av0<=A[15:8]; av1<=A[7:0];
                    b0<=B[31:24]; b1<=B[23:16]; bv0<=B[15:8]; bv1<=B[7:0];
                    idx<=0; acc<=0; state<=CALC;
                end
                CALC: begin
                    case(idx)
                        0: begin acc<=a0*b0 + a1*bv0; C[71:54]<=a0*b0 + a1*bv0; end // c00
                        1: begin acc<=a0*b1 + a1*bv1; C[53:36]<=a0*b1 + a1*bv1; end // c01
                        2: begin acc<=av0*b0 + av1*bv0; C[35:18]<=av0*b0 + av1*bv0; end // c10
                        3: begin acc<=av0*b1 + av1*bv1; C[17:0]<=av0*b1 + av1*bv1; state<=FINISH; end
                    endcase
                    idx<=idx+1'b1;
                end
                FINISH: begin done<=1; state<=IDLE; end
                default: state<=IDLE;
            endcase
        end
    end
endmodule
