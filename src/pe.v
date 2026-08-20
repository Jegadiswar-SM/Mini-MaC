// One reusable signed Int8 MAC datapath. Four instances are used in parallel
// for the four output columns of the active matrix row.
module pe #(
    parameter DATA_W = 8
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  enable,
    input  wire                  clear_acc,
    input  wire [DATA_W-1:0]     a_in,
    input  wire [DATA_W-1:0]     w_in,
    output reg  [31:0]            acc_out
);
    localparam MUL_W = DATA_W * 2;
    wire signed [MUL_W-1:0] product = $signed(a_in) * $signed(w_in);
    wire signed [31:0] product_ext = {{(32-MUL_W){product[MUL_W-1]}}, product};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc_out <= 32'd0;
        end else if (enable) begin
            if (clear_acc)
                acc_out <= product_ext;
            else
                acc_out <= acc_out + product_ext;
        end
    end
endmodule
