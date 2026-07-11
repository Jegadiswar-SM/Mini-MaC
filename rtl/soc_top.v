module soc_top (
    input  wire        clk,
    input  wire        rst_n
);

    wire [31:0] instr_addr      /* verilator public_flat_rd */;
    wire        dma_busy        /* verilator public_flat_rd */;
    wire        mac_done        /* verilator public_flat_rd */;
    wire [3:0]  mac_core_active /* verilator public_flat_rd */;

    wire instr_req, instr_gnt, instr_rvalid;
    wire [31:0] instr_rdata;
    wire cpu_req, cpu_gnt, cpu_rvalid, cpu_we;
    wire [3:0]  cpu_be;
    wire [31:0] cpu_addr, cpu_wdata, cpu_rdata;

    wire dma_m_req, dma_m_gnt, dma_m_rvalid, dma_m_we;
    wire [31:0] dma_m_addr, dma_m_wdata, dma_m_rdata;

    wire [31:0] apb_paddr, apb_pwdata, apb_bus_data, cpu_rdata_apb;
    wire        apb_psel, apb_penable, apb_pwrite, apb_pready, cpu_gnt_apb, cpu_rvalid_apb;
    wire [5:0]  s_psel;
    wire [31:0] s0_prdata, s1_prdata;

    wire [31:0] cpu_rdata_mem;
    wire        cpu_rvalid_mem;

    reg [1:0] rst_sync;
    wire rst_n_int;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) rst_sync <= 2'b0;
        else rst_sync <= {rst_sync[0], 1'b1};
    end
    assign rst_n_int = rst_sync[1];

    wire sel_periph = (cpu_addr[31:20] == 12'h400);
    wire sel_mem    = !sel_periph;

    ibex_top #(.RV32M(ibex_pkg::RV32MFast), .RV32B(ibex_pkg::RV32BNone), .SecureIbex(1'b0)) u_core (
        .clk_i(clk), .rst_ni(rst_n_int), .test_en_i(1'b0), .hart_id_i(32'h0), .boot_addr_i(32'h0),
        .instr_req_o(instr_req), .instr_gnt_i(instr_gnt), .instr_addr_o(instr_addr),
        .instr_rdata_i(instr_rdata), .instr_rvalid_i(instr_rvalid),
        .instr_err_i(1'b0), .instr_rdata_intg_i(7'h0),
        .data_req_o(cpu_req), .data_gnt_i(cpu_gnt), .data_we_o(cpu_we), .data_be_o(cpu_be),
        .data_addr_o(cpu_addr), .data_wdata_o(cpu_wdata), .data_rdata_i(cpu_rdata), .data_rvalid_i(cpu_rvalid),
        .data_err_i(1'b0), .data_rdata_intg_i(7'h0), .data_wdata_intg_o(),
        .fetch_enable_i(4'hA), .debug_req_i(1'b0), .scan_rst_ni(1'b1), .irq_nm_i(1'b0),
        .irq_software_i(1'b0), .irq_timer_i(1'b0), .irq_external_i(1'b0), .irq_fast_i(15'h0),
        .scramble_key_valid_i(1'b0), .scramble_key_i(128'h0), .scramble_nonce_i(64'h0), .scramble_req_o(),
        .ram_cfg_icache_tag_i(10'h0), .ram_cfg_icache_data_i(10'h0), .ram_cfg_rsp_icache_tag_o(), .ram_cfg_rsp_icache_data_o(),
        .alert_minor_o(), .alert_major_internal_o(), .alert_major_bus_o(), .core_sleep_o(),
        .crash_dump_o(), .double_fault_seen_o(), .lockstep_cmp_en_o(), .data_req_shadow_o(),
        .data_we_shadow_o(), .data_be_shadow_o(), .data_addr_shadow_o(), .data_wdata_shadow_o(),
        .data_wdata_intg_shadow_o(), .instr_req_shadow_o(), .instr_addr_shadow_o()
    );

    wire        mac0_req, mac0_gnt, mac0_rvalid, mac0_we;
    wire [31:0] mac0_addr, mac0_wdata, mac0_rdata;
    wire        mac1_req, mac1_gnt, mac1_rvalid, mac1_we;
    wire [31:0] mac1_addr, mac1_wdata, mac1_rdata;
    wire        mac2_req, mac2_gnt, mac2_rvalid, mac2_we;
    wire [31:0] mac2_addr, mac2_wdata, mac2_rdata;
    wire        mac3_req, mac3_gnt, mac3_rvalid, mac3_we;
    wire [31:0] mac3_addr, mac3_wdata, mac3_rdata;

    wire [3:0] mac_reqs   = {mac3_req, mac2_req, mac1_req, mac0_req};
    wire [3:0] mac_conds   = {mac0_gnt, mac1_gnt, mac2_gnt, mac3_gnt};
    wire [3:0] mac_rvalids = {mac0_rvalid, mac1_rvalid, mac2_rvalid, mac3_rvalid};

    wire [31:0] mac_addrs  [0:3];
    wire [31:0] mac_wdatas [0:3];
    wire [31:0] mac_rdatas [0:3];
    wire [3:0]  mac_wes;

    assign mac_addrs[0] = mac0_addr;
    assign mac_addrs[1] = mac1_addr;
    assign mac_addrs[2] = mac2_addr;
    assign mac_addrs[3] = mac3_addr;
    assign mac_wdatas[0] = mac0_wdata;
    assign mac_wdatas[1] = mac1_wdata;
    assign mac_wdatas[2] = mac2_wdata;
    assign mac_wdatas[3] = mac3_wdata;
    assign mac_wes = {mac3_we, mac2_we, mac1_we, mac0_we};

    mem_subsystem #(.NUM_MAC_MASTERS(4)) u_mem (
        .clk(clk), .rst_n(rst_n_int),
        .instr_req(instr_req), .instr_addr(instr_addr), .instr_rdata(instr_rdata),
        .instr_rvalid(instr_rvalid), .instr_gnt(instr_gnt),
        .cpu_req(cpu_req && sel_mem), .cpu_addr(cpu_addr), .cpu_we(cpu_we),
        .cpu_be(cpu_be), .cpu_wdata(cpu_wdata),
        .cpu_rdata(cpu_rdata_mem), .cpu_rvalid(cpu_rvalid_mem),
        .dma_req(dma_m_req), .dma_addr(dma_m_addr), .dma_we(dma_m_we),
        .dma_wdata(dma_m_wdata), .dma_rdata(dma_m_rdata),
        .dma_gnt(dma_m_gnt), .dma_rvalid(dma_m_rvalid),
        .mac_req(mac_reqs), .mac_addr(mac_addrs), .mac_we(mac_wes),
        .mac_wdata(mac_wdatas), .mac_rdata(mac_rdatas),
        .mac_gnt(mac_conds), .mac_rvalid(mac_rvalids)
    );

    assign mac0_gnt = mac_conds[0];
    assign mac1_gnt = mac_conds[1];
    assign mac2_gnt = mac_conds[2];
    assign mac3_gnt = mac_conds[3];
    assign mac0_rdata = mac_rdatas[0];
    assign mac1_rdata = mac_rdatas[1];
    assign mac2_rdata = mac_rdatas[2];
    assign mac3_rdata = mac_rdatas[3];
    assign mac0_rvalid = mac_rvalids[0];
    assign mac1_rvalid = mac_rvalids[1];
    assign mac2_rvalid = mac_rvalids[2];
    assign mac3_rvalid = mac_rvalids[3];

    obi_to_apb u_bridge (
        .clk(clk), .rst_n(rst_n_int),
        .obi_req(cpu_req && sel_periph), .obi_gnt(cpu_gnt_apb), .obi_addr(cpu_addr),
        .obi_we(cpu_we), .obi_wdata(cpu_wdata),
        .obi_rvalid(cpu_rvalid_apb), .obi_rdata(cpu_rdata_apb),
        .paddr(apb_paddr), .psel(apb_psel), .penable(apb_penable),
        .pwrite(apb_pwrite), .pwdata(apb_pwdata), .pready(apb_pready), .prdata(apb_bus_data)
    );

    apb_bus u_bus (
        .m_paddr(apb_paddr), .m_psel(apb_psel), .m_penable(apb_penable),
        .m_pwrite(apb_pwrite), .m_pwdata(apb_pwdata),
        .m_prdata(apb_bus_data), .m_pready(apb_pready),
        .s_psel(s_psel),
        .s0_prdata(s0_prdata), .s0_pready(1'b1),
        .s1_prdata(s1_prdata), .s1_pready(1'b1),
        .s2_prdata(32'h0), .s2_pready(1'b1),
        .s3_prdata(32'h0), .s3_pready(1'b1),
        .s4_prdata(32'h0), .s4_pready(1'b1),
        .s5_prdata(32'h0), .s5_pready(1'b1)
    );

    wire dma_done, dma_err, dma_abort;
    wire [31:0] d_src, d_dst;
    wire [15:0] d_len;
    wire        d_start;

    dma_regs u_dma_regs (
        .clk(clk), .rst_n(rst_n_int),
        .psel(s_psel[0]), .penable(apb_penable), .paddr(apb_paddr),
        .pwrite(apb_pwrite), .pwdata(apb_pwdata), .prdata(s0_prdata), .pready(),
        .src_addr_o(d_src), .dst_addr_o(d_dst), .length_o(d_len),
        .start_o(d_start), .abort_o(dma_abort),
        .busy_i(dma_busy), .done_i(dma_done), .err_i(dma_err),
        .irq_ack_o()
    );

    dma_master u_dma_core (
        .clk(clk), .rst_n(rst_n_int),
        .src_addr_i(d_src), .dst_addr_i(d_dst), .length_i(d_len),
        .start_i(d_start), .busy_o(dma_busy), .done_o(dma_done), .err_o(dma_err),
        .req_o(dma_m_req), .gnt_i(dma_m_gnt), .addr_o(dma_m_addr), .we_o(dma_m_we),
        .wdata_o(dma_m_wdata), .rvalid_i(dma_m_rvalid), .rdata_i(dma_m_rdata)
    );

    mac_multicore #(
        .ROWS(4), .COLS(4), .DATA_W(8), .NUM_CORES(4)
    ) u_mac (
        .clk(clk), .rst_n(rst_n_int),
        .paddr(apb_paddr), .psel(s_psel[1]), .penable(apb_penable),
        .pwrite(apb_pwrite), .pwdata(apb_pwdata), .prdata(s1_prdata), .pready(),
        .m_req_o_0(mac0_req), .m_gnt_i_0(mac0_gnt),
        .m_addr_o_0(mac0_addr), .m_we_o_0(mac0_we),
        .m_wdata_o_0(mac0_wdata), .m_rvalid_i_0(mac0_rvalid), .m_rdata_i_0(mac0_rdata),
        .m_req_o_1(mac1_req), .m_gnt_i_1(mac1_gnt),
        .m_addr_o_1(mac1_addr), .m_we_o_1(mac1_we),
        .m_wdata_o_1(mac1_wdata), .m_rvalid_i_1(mac1_rvalid), .m_rdata_i_1(mac1_rdata),
        .m_req_o_2(mac2_req), .m_gnt_i_2(mac2_gnt),
        .m_addr_o_2(mac2_addr), .m_we_o_2(mac2_we),
        .m_wdata_o_2(mac2_wdata), .m_rvalid_i_2(mac2_rvalid), .m_rdata_i_2(mac2_rdata),
        .m_req_o_3(mac3_req), .m_gnt_i_3(mac3_gnt),
        .m_addr_o_3(mac3_addr), .m_we_o_3(mac3_we),
        .m_wdata_o_3(mac3_wdata), .m_rvalid_i_3(mac3_rvalid), .m_rdata_i_3(mac3_rdata),
        .done_o(mac_done),
        .core_active_o(mac_core_active)
    );

    wire dma_stall = dma_m_req && !dma_m_gnt;
    wire pe_active  = |mac_core_active;
    wire acc_ovfl   = 1'b0;

    telemetry u_telemetry (
        .clk(clk), .rst_n(rst_n_int),
        .pe_valid_i(mac_done), .dma_stall_i(dma_stall),
        .acc_ovfl_i(acc_ovfl), .pe_active_i(pe_active),
        .paddr(apb_paddr), .psel(s_psel[2]), .penable(apb_penable),
        .pwrite(apb_pwrite), .pwdata(apb_pwdata),
        .prdata(), .pready()
    );

    assign cpu_gnt    = sel_periph ? cpu_gnt_apb    : 1'b1;
    assign cpu_rvalid = sel_periph ? cpu_rvalid_apb : cpu_rvalid_mem;
    assign cpu_rdata  = sel_periph ? cpu_rdata_apb  : cpu_rdata_mem;

endmodule
