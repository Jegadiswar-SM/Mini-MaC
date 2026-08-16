// Explicit scalar ports are intentional: they make every PE connection
// unambiguous in both Verilator and synthesis (no unpacked-array port ABI).
module systolic_array #(
    parameter DATA_W = 8
) (
    input wire clk, input wire rst_n, input wire enable, input wire load_wgt,
    input wire [7:0] row_in_0, row_in_1, row_in_2, row_in_3,
    input wire [7:0] w_in_0_0, w_in_0_1, w_in_0_2, w_in_0_3,
    input wire [7:0] w_in_1_0, w_in_1_1, w_in_1_2, w_in_1_3,
    input wire [7:0] w_in_2_0, w_in_2_1, w_in_2_2, w_in_2_3,
    input wire [7:0] w_in_3_0, w_in_3_1, w_in_3_2, w_in_3_3,
    input wire [31:0] col_in_0, col_in_1, col_in_2, col_in_3,
    output wire [31:0] col_out_0, col_out_1, col_out_2, col_out_3
);
    wire [7:0] a01, a02, a03, a04, a11, a12, a13, a14, a21, a22, a23, a24, a31, a32, a33, a34;
    wire [31:0] c10, c20, c30, c40, c11, c21, c31, c41, c12, c22, c32, c42, c13, c23, c33, c43;
    pe #(.ROW(0),.COL(0)) p00 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(row_in_0),.w_in(w_in_0_0),.acc_in(col_in_0),.a_out(a01),.acc_out(c10));
    pe #(.ROW(0),.COL(1)) p01 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a01),.w_in(w_in_0_1),.acc_in(col_in_1),.a_out(a02),.acc_out(c11));
    pe #(.ROW(0),.COL(2)) p02 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a02),.w_in(w_in_0_2),.acc_in(col_in_2),.a_out(a03),.acc_out(c12));
    pe #(.ROW(0),.COL(3)) p03 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a03),.w_in(w_in_0_3),.acc_in(col_in_3),.a_out(),.acc_out(c13));
    pe #(.ROW(1),.COL(0)) p10 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(row_in_1),.w_in(w_in_1_0),.acc_in(c10),.a_out(a11),.acc_out(c20));
    pe #(.ROW(1),.COL(1)) p11 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a11),.w_in(w_in_1_1),.acc_in(c11),.a_out(a12),.acc_out(c21));
    pe #(.ROW(1),.COL(2)) p12 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a12),.w_in(w_in_1_2),.acc_in(c12),.a_out(a13),.acc_out(c22));
    pe #(.ROW(1),.COL(3)) p13 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a13),.w_in(w_in_1_3),.acc_in(c13),.a_out(),.acc_out(c23));
    pe #(.ROW(2),.COL(0)) p20 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(row_in_2),.w_in(w_in_2_0),.acc_in(c20),.a_out(a21),.acc_out(c30));
    pe #(.ROW(2),.COL(1)) p21 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a21),.w_in(w_in_2_1),.acc_in(c21),.a_out(a22),.acc_out(c31));
    pe #(.ROW(2),.COL(2)) p22 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a22),.w_in(w_in_2_2),.acc_in(c22),.a_out(a23),.acc_out(c32));
    pe #(.ROW(2),.COL(3)) p23 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a23),.w_in(w_in_2_3),.acc_in(c23),.a_out(),.acc_out(c33));
    pe #(.ROW(3),.COL(0)) p30 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(row_in_3),.w_in(w_in_3_0),.acc_in(c30),.a_out(a31),.acc_out(c40));
    pe #(.ROW(3),.COL(1)) p31 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a31),.w_in(w_in_3_1),.acc_in(c31),.a_out(a32),.acc_out(c41));
    pe #(.ROW(3),.COL(2)) p32 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a32),.w_in(w_in_3_2),.acc_in(c32),.a_out(a33),.acc_out(c42));
    pe #(.ROW(3),.COL(3)) p33 (.clk(clk),.rst_n(rst_n),.enable(enable),.load_wgt(load_wgt),.a_in(a33),.w_in(w_in_3_3),.acc_in(c33),.a_out(),.acc_out(c43));
    assign col_out_0=c40; assign col_out_1=c41; assign col_out_2=c42; assign col_out_3=c43;
endmodule
