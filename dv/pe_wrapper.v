module pe_wrapper (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        load_wgt,
    input  logic [7:0]  a_in,
    input  logic [7:0]  w_in,
    input  logic [31:0] acc_in,
    output logic [7:0]  a_out,
    output logic [31:0] acc_out
);

    pe u_pe (
        .clk(clk),
        .rst_n(rst_n),
        .load_wgt(load_wgt),
        .a_in(a_in),
        .w_in(w_in),
        .acc_in(acc_in),
        .a_out(a_out),
        .acc_out(acc_out)
    );

endmodule
