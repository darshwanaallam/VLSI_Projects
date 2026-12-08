module fifo (
    input clk,
    input rst,
    input wr_en,
    input rd_en,
    input [63:0] din,

    output reg [63:0] dout,
    output full,
    output empty
);

    reg [63:0] mem [0:31];

    reg [4:0] wr_ptr;
    reg [4:0] rd_ptr;

    reg [5:0] count;

    assign full  = (count == 32);
    assign empty = (count == 0);

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count  <= 0;
            dout   <= 0;
        end
        else begin

            // Write operation
            if (wr_en && !full) begin
                mem[wr_ptr] <= din;
                wr_ptr <= wr_ptr + 1;
            end

            // Read operation
            if (rd_en && !empty) begin
                dout <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1;
            end

            // Update FIFO count
            case ({wr_en && !full, rd_en && !empty})
                2'b10: count <= count + 1;
                2'b01: count <= count - 1;
                default: count <= count;
            endcase

        end
    end

endmodule
