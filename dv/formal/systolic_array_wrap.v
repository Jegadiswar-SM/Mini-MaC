module systolic_array_wrap #(
    parameter ROWS   = 4,
    parameter COLS   = 4,
    parameter DATA_W = 8
) (
    input  wire                      clk,
    input  wire                      rst_n,
    input  wire                      load_wgt,
    input  wire [DATA_W*ROWS-1:0]    row_in_flat,
    input  wire [DATA_W*ROWS*COLS-1:0] w_in_flat,
    input  wire [32*COLS-1:0]        col_in_flat,
    output wire [32*COLS-1:0]        col_out_flat
);

    wire [DATA_W-1:0]   row_in  [0:ROWS-1];
    wire [DATA_W-1:0]   w_in    [0:ROWS-1][0:COLS-1];
    wire [31:0]          col_in  [0:COLS-1];
    wire [31:0]          col_out [0:COLS-1];

    genvar i, j;
    generate
        for (i = 0; i < ROWS; i = i + 1) begin : gen_unpack_row
            assign row_in[i] = row_in_flat[i*DATA_W +: DATA_W];
            for (j = 0; j < COLS; j = j + 1) begin : gen_unpack_col
                assign w_in[i][j] = w_in_flat[(i*COLS+j)*DATA_W +: DATA_W];
            end
        end
        for (i = 0; i < COLS; i = i + 1) begin : gen_unpack_col_in
            assign col_in[i] = col_in_flat[i*32 +: 32];
            assign col_out_flat[i*32 +: 32] = col_out[i];
        end
    endgenerate

    systolic_array #(
        .ROWS(ROWS), .COLS(COLS), .DATA_W(DATA_W)
    ) u_array (
        .clk(clk), .rst_n(rst_n), .load_wgt(load_wgt),
        .row_in(row_in), .w_in(w_in),
        .col_in(col_in), .col_out(col_out)
    );

endmodule
