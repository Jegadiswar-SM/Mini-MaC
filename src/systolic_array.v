// Four physical MACs replace the original sixteen-PE spatial array.
// The controller presents one activation and four column weights per cycle;
// four K cycles form one output row before the next row is selected.
module systolic_array #(
    parameter DATA_W = 8
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  enable,
    input  wire                  clear_acc,
    input  wire [DATA_W-1:0]     activation_in,
    input  wire [DATA_W-1:0]     weight_0,
    input  wire [DATA_W-1:0]     weight_1,
    input  wire [DATA_W-1:0]     weight_2,
    input  wire [DATA_W-1:0]     weight_3,
    output wire [31:0]            acc_out_0,
    output wire [31:0]            acc_out_1,
    output wire [31:0]            acc_out_2,
    output wire [31:0]            acc_out_3
);
    pe #(.DATA_W(DATA_W)) pe_0 (
        .clk(clk), .rst_n(rst_n), .enable(enable), .clear_acc(clear_acc),
        .a_in(activation_in), .w_in(weight_0), .acc_out(acc_out_0)
    );
    pe #(.DATA_W(DATA_W)) pe_1 (
        .clk(clk), .rst_n(rst_n), .enable(enable), .clear_acc(clear_acc),
        .a_in(activation_in), .w_in(weight_1), .acc_out(acc_out_1)
    );
    pe #(.DATA_W(DATA_W)) pe_2 (
        .clk(clk), .rst_n(rst_n), .enable(enable), .clear_acc(clear_acc),
        .a_in(activation_in), .w_in(weight_2), .acc_out(acc_out_2)
    );
    pe #(.DATA_W(DATA_W)) pe_3 (
        .clk(clk), .rst_n(rst_n), .enable(enable), .clear_acc(clear_acc),
        .a_in(activation_in), .w_in(weight_3), .acc_out(acc_out_3)
    );
endmodule
