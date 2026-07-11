/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off PINCONNECTEMPTY */
/* verilator lint_off UNUSEDPARAM */
module mac_multicore #(
    parameter ROWS   = 128,
    parameter COLS   = 128,
    parameter DATA_W = 8,
    parameter NUM_CORES = 4
) (
    input  wire        clk,
    input  wire        rst_n,

    input  wire [31:0] paddr,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [31:0] pwdata,
    output wire [31:0] prdata,
    output wire        pready,

    output wire        m_req_o_0,
    input  wire        m_gnt_i_0,
    output wire [31:0] m_addr_o_0,
    output wire        m_we_o_0,
    output wire [31:0] m_wdata_o_0,
    input  wire        m_rvalid_i_0,
    input  wire [31:0] m_rdata_i_0,

    output wire        m_req_o_1,
    input  wire        m_gnt_i_1,
    output wire [31:0] m_addr_o_1,
    output wire        m_we_o_1,
    output wire [31:0] m_wdata_o_1,
    input  wire        m_rvalid_i_1,
    input  wire [31:0] m_rdata_i_1,

    output wire        m_req_o_2,
    input  wire        m_gnt_i_2,
    output wire [31:0] m_addr_o_2,
    output wire        m_we_o_2,
    output wire [31:0] m_wdata_o_2,
    input  wire        m_rvalid_i_2,
    input  wire [31:0] m_rdata_i_2,

    output wire        m_req_o_3,
    input  wire        m_gnt_i_3,
    output wire [31:0] m_addr_o_3,
    output wire        m_we_o_3,
    output wire [31:0] m_wdata_o_3,
    input  wire        m_rvalid_i_3,
    input  wire [31:0] m_rdata_i_3,

    output wire        done_o,
    output wire [3:0]  core_active_o
);

    wire        global_start;
    wire [1:0]  mode;
    wire [3:0]  core_en;
    wire [3:0]  core_done;
    wire [31:0] base_wgt_addr;
    wire [31:0] base_act_addr;
    wire [31:0] base_res_addr;
    wire [7:0]  dim_m, dim_k, dim_n;

    mac_multicore_regs u_regs (
        .clk(clk), .rst_n(rst_n),
        .paddr(paddr), .psel(psel), .penable(penable),
        .pwrite(pwrite), .pwdata(pwdata),
        .prdata(prdata), .pready(pready),
        .global_start_o(global_start),
        .mode_o(mode),
        .core_en_o(core_en),
        .core_done_i(core_done),
        .base_wgt_addr_o(base_wgt_addr),
        .base_act_addr_o(base_act_addr),
        .base_res_addr_o(base_res_addr),
        .dim_m_o(dim_m), .dim_k_o(dim_k), .dim_n_o(dim_n)
    );

    reg [3:0] core_done_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            core_done_r <= 4'b0000;
        else begin
            core_done_r <= core_done;
            if (global_start)
                core_done_r <= 4'b0000;
        end
    end

    assign done_o = &core_done_r;
    assign core_active_o = ~core_done_r;

    wire core_start_0 = global_start && core_en[0] && ~core_done_r[0];
    wire core_start_1 = global_start && core_en[1] && ~core_done_r[1];
    wire core_start_2 = global_start && core_en[2] && ~core_done_r[2];
    wire core_start_3 = global_start && core_en[3] && ~core_done_r[3];

    mac_core #(.ROWS(ROWS), .COLS(COLS), .DATA_W(DATA_W)) u_core_0 (
        .clk(clk), .rst_n(rst_n),
        .paddr(32'h0), .psel(1'b0), .penable(1'b0),
        .pwrite(1'b0), .pwdata(32'd0), .prdata(), .pready(),
        .m_req_o(m_req_o_0), .m_gnt_i(m_gnt_i_0),
        .m_addr_o(m_addr_o_0), .m_we_o(m_we_o_0),
        .m_wdata_o(m_wdata_o_0),
        .m_rvalid_i(m_rvalid_i_0), .m_rdata_i(m_rdata_i_0),
        .core_start_i(core_start_0), .core_done_o(core_done[0])
    );

    mac_core #(.ROWS(ROWS), .COLS(COLS), .DATA_W(DATA_W)) u_core_1 (
        .clk(clk), .rst_n(rst_n),
        .paddr(32'h0), .psel(1'b0), .penable(1'b0),
        .pwrite(1'b0), .pwdata(32'd0), .prdata(), .pready(),
        .m_req_o(m_req_o_1), .m_gnt_i(m_gnt_i_1),
        .m_addr_o(m_addr_o_1), .m_we_o(m_we_o_1),
        .m_wdata_o(m_wdata_o_1),
        .m_rvalid_i(m_rvalid_i_1), .m_rdata_i(m_rdata_i_1),
        .core_start_i(core_start_1), .core_done_o(core_done[1])
    );

    mac_core #(.ROWS(ROWS), .COLS(COLS), .DATA_W(DATA_W)) u_core_2 (
        .clk(clk), .rst_n(rst_n),
        .paddr(32'h0), .psel(1'b0), .penable(1'b0),
        .pwrite(1'b0), .pwdata(32'd0), .prdata(), .pready(),
        .m_req_o(m_req_o_2), .m_gnt_i(m_gnt_i_2),
        .m_addr_o(m_addr_o_2), .m_we_o(m_we_o_2),
        .m_wdata_o(m_wdata_o_2),
        .m_rvalid_i(m_rvalid_i_2), .m_rdata_i(m_rdata_i_2),
        .core_start_i(core_start_2), .core_done_o(core_done[2])
    );

    mac_core #(.ROWS(ROWS), .COLS(COLS), .DATA_W(DATA_W)) u_core_3 (
        .clk(clk), .rst_n(rst_n),
        .paddr(32'h0), .psel(1'b0), .penable(1'b0),
        .pwrite(1'b0), .pwdata(32'd0), .prdata(), .pready(),
        .m_req_o(m_req_o_3), .m_gnt_i(m_gnt_i_3),
        .m_addr_o(m_addr_o_3), .m_we_o(m_we_o_3),
        .m_wdata_o(m_wdata_o_3),
        .m_rvalid_i(m_rvalid_i_3), .m_rdata_i(m_rdata_i_3),
        .core_start_i(core_start_3), .core_done_o(core_done[3])
    );

endmodule
