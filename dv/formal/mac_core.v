/* verilator lint_off UNUSEDSIGNAL */
module mac_core #(
    parameter ROWS   = 128,
    parameter COLS   = 128,
    parameter DATA_W = 8
) (
    input  wire        clk,
    input  wire        rst_n,

    input  wire [31:0] paddr,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [31:0] pwdata,
    output reg  [31:0] prdata,
    output wire        pready,

    output reg         m_req_o,
    input  wire        m_gnt_i,
    output reg  [31:0] m_addr_o,
    output reg         m_we_o,
    output reg  [31:0] m_wdata_o,
    input  wire        m_rvalid_i,
    input  wire [31:0] m_rdata_i,

    input  wire        core_start_i,
    output reg         core_done_o
);

    assign pready = 1'b1;

    localparam PIPELINE_DEPTH = 3;
    localparam WGT_WORDS_PER_ROW = (COLS * DATA_W + 31) / 32;
    localparam ACT_WORDS_PER_ROW = (ROWS * DATA_W + 31) / 32;
    localparam RES_WORDS_PER_ROW = COLS;
    localparam [15:0] COLS_16 = COLS[15:0];
    localparam [7:0]  COLS_8  = COLS[7:0];
    localparam ROW_IDX_W = $clog2(ROWS > 1 ? ROWS : 2);
    localparam COL_IDX_W = $clog2(COLS > 1 ? COLS : 2);

    localparam [3:0]
        ST_IDLE        = 4'd0,
        ST_WGT_LOAD    = 4'd1,
        ST_WGT_PRESENT = 4'd2,
        ST_ACT_LOAD    = 4'd3,
        ST_FEED        = 4'd4,
        ST_DRAIN       = 4'd5,
        ST_RES_STORE   = 4'd6,
        ST_ROW_NEXT    = 4'd7,
        ST_DONE        = 4'd8;

    reg [3:0]  state;
    reg [7:0]  reg_m, reg_k, reg_n;
    reg [31:0] wgt_addr, act_addr, res_addr;

    reg [15:0] wgt_xfer_cnt;
    reg [15:0] wgt_total;
    reg [7:0]  wgt_row_cnt;
    reg [3:0]  wgt_word_in_row;
    reg [7:0]  act_word_cnt;
    reg [7:0]  row_cnt;
    reg [7:0]  feed_cnt;
    reg [15:0] drain_cnt;
    reg [7:0]  res_xfer_cnt;

    reg [DATA_W-1:0] wgt_buf [0:ROWS-1][0:COLS-1];
    reg [DATA_W-1:0] act_buf [0:ROWS-1];
    reg [31:0]        res_buf [0:COLS-1];

    reg        load_wgt_r;
    reg [DATA_W-1:0] row_in_r [0:ROWS-1];

    wire [DATA_W-1:0] w_in_wires [0:ROWS-1][0:COLS-1];
    wire [31:0]        col_in_wires [0:COLS-1];
    wire [31:0]        col_out_wires [0:COLS-1];

    genvar gi, gj;
    generate
        for (gi = 0; gi < ROWS; gi = gi + 1) begin : gen_wgt_r
            for (gj = 0; gj < COLS; gj = gj + 1) begin : gen_wgt_c
                assign w_in_wires[gi][gj] = wgt_buf[gi][gj];
            end
        end
    endgenerate

    genvar gk;
    generate
        for (gk = 0; gk < COLS; gk = gk + 1) begin : gen_col_in
            assign col_in_wires[gk] = 32'd0;
        end
    endgenerate

    systolic_array #(
        .ROWS(ROWS), .COLS(COLS), .DATA_W(DATA_W)
    ) u_array (
        .clk      (clk),
        .rst_n    (rst_n),
        .load_wgt (load_wgt_r),
        .row_in   (row_in_r),
        .w_in     (w_in_wires),
        .col_in   (col_in_wires),
        .col_out  (col_out_wires)
    );

    wire [15:0] drain_limit = COLS_16 + {8'd0, PIPELINE_DEPTH[7:0]} + 16'd3;
    wire [15:0] wgt_total_calc = {8'd0, reg_k} * {8'd0, reg_n};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= ST_IDLE;
        else begin
            case (state)
                ST_IDLE:
                    if (core_start_i) state <= ST_WGT_LOAD;

                ST_WGT_LOAD:
                    if (m_rvalid_i && wgt_xfer_cnt == wgt_total - 1)
                        state <= ST_WGT_PRESENT;

                ST_WGT_PRESENT:
                    state <= ST_ACT_LOAD;

                ST_ACT_LOAD:
                    if (m_rvalid_i && act_word_cnt == ACT_WORDS_PER_ROW[7:0] - 1)
                        state <= ST_FEED;

                ST_FEED:
                    if (feed_cnt == COLS_8 - 1)
                        state <= ST_DRAIN;

                ST_DRAIN:
                    if (drain_cnt == drain_limit)
                        state <= ST_RES_STORE;

                ST_RES_STORE:
                    if (res_xfer_cnt == RES_WORDS_PER_ROW[7:0] - 1)
                        state <= ST_ROW_NEXT;

                ST_ROW_NEXT:
                    if (row_cnt == reg_m - 1)
                        state <= ST_DONE;
                    else
                        state <= ST_ACT_LOAD;

                ST_DONE: state <= ST_IDLE;

                default: state <= ST_IDLE;
            endcase
        end
    end

    wire [31:0] row_offset = {24'd0, row_cnt[3:0], 4'd0};
    wire [31:0] res_xfer_offset = {24'd0, res_xfer_cnt[5:0], 2'b00};
    wire [31:0] res_offset = row_offset + res_xfer_offset;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            reg_m         <= 8'd4;
            reg_k         <= 8'd4;
            reg_n         <= 8'd4;
            wgt_addr      <= 32'h10000000;
            act_addr      <= 32'h10000010;
            res_addr      <= 32'h10000020;
            wgt_xfer_cnt  <= 16'd0;
            wgt_total     <= 16'd0;
            wgt_row_cnt   <= 8'd0;
            wgt_word_in_row <= 4'd0;
            act_word_cnt  <= 8'd0;
            row_cnt       <= 8'd0;
            feed_cnt      <= 8'd0;
            drain_cnt     <= 16'd0;
            res_xfer_cnt  <= 8'd0;
            load_wgt_r    <= 1'b0;
            core_done_o   <= 1'b0;
            m_req_o       <= 1'b0;
            m_addr_o      <= 32'd0;
            m_we_o        <= 1'b0;
            m_wdata_o     <= 32'd0;
        end else begin
            load_wgt_r  <= 1'b0;
            m_req_o     <= 1'b0;
            core_done_o <= 1'b0;

            if (psel && penable && pwrite) begin
                case (paddr[7:0])
                    8'h08: {reg_m, reg_k, reg_n} <= pwdata[23:0];
                    8'h10: wgt_addr <= pwdata;
                    8'h14: act_addr <= pwdata;
                    8'h18: res_addr <= pwdata;
                    default: ;
                endcase
            end

            case (state)
                ST_IDLE: begin
                    wgt_xfer_cnt  <= 16'd0;
                    wgt_total     <= wgt_total_calc;
                    wgt_row_cnt   <= 8'd0;
                    wgt_word_in_row <= 4'd0;
                    act_word_cnt  <= 8'd0;
                    row_cnt       <= 8'd0;
                    feed_cnt      <= 8'd0;
                    drain_cnt     <= 16'd0;
                    res_xfer_cnt  <= 8'd0;
                    core_done_o   <= 1'b0;
                end

                ST_WGT_LOAD: begin
                    if (!m_req_o) begin
                        m_req_o  <= 1'b1;
                        m_we_o   <= 1'b0;
                        m_addr_o <= wgt_addr + {16'd0, wgt_xfer_cnt[13:0], 2'b00};
                    end
                    if (m_rvalid_i) begin
                        wgt_buf[wgt_row_cnt[ROW_IDX_W-1:0]][{2'd0, wgt_word_in_row} * 4]
                            <= m_rdata_i[DATA_W-1:0];
                        wgt_buf[wgt_row_cnt[ROW_IDX_W-1:0]][{2'd0, wgt_word_in_row} * 4 + 1]
                            <= m_rdata_i[DATA_W*2-1:DATA_W];
                        wgt_buf[wgt_row_cnt[ROW_IDX_W-1:0]][{2'd0, wgt_word_in_row} * 4 + 2]
                            <= m_rdata_i[DATA_W*3-1:DATA_W*2];
                        wgt_buf[wgt_row_cnt[ROW_IDX_W-1:0]][{2'd0, wgt_word_in_row} * 4 + 3]
                            <= m_rdata_i[DATA_W*4-1:DATA_W*3];
                        wgt_xfer_cnt <= wgt_xfer_cnt + 16'd1;
                        if (wgt_word_in_row == WGT_WORDS_PER_ROW[3:0] - 1) begin
                            wgt_word_in_row <= 4'd0;
                            wgt_row_cnt     <= wgt_row_cnt + 8'd1;
                        end else begin
                            wgt_word_in_row <= wgt_word_in_row + 4'd1;
                        end
                    end
                end

                ST_WGT_PRESENT: begin
                    load_wgt_r <= 1'b1;
                end

                ST_ACT_LOAD: begin
                    if (!m_req_o) begin
                        m_req_o  <= 1'b1;
                        m_we_o   <= 1'b0;
                        m_addr_o <= act_addr + {24'd0, act_word_cnt[5:0], 2'b00};
                    end
                    if (m_rvalid_i) begin
                        act_buf[{3'd0, act_word_cnt} * 4 + 0] <= m_rdata_i[DATA_W-1:0];
                        act_buf[{3'd0, act_word_cnt} * 4 + 1] <= m_rdata_i[DATA_W*2-1:DATA_W];
                        act_buf[{3'd0, act_word_cnt} * 4 + 2] <= m_rdata_i[DATA_W*3-1:DATA_W*2];
                        act_buf[{3'd0, act_word_cnt} * 4 + 3] <= m_rdata_i[DATA_W*4-1:DATA_W*3];
                        act_word_cnt <= act_word_cnt + 8'd1;
                    end
                end

                ST_FEED: begin
                    feed_cnt <= feed_cnt + 8'd1;
                end

                ST_DRAIN: begin
                    drain_cnt <= drain_cnt + 16'd1;
                    if (drain_cnt >= COLS_16) begin
                        res_buf[drain_cnt[COL_IDX_W-1:0] - COLS_8[COL_IDX_W-1:0]] <=
                            col_out_wires[drain_cnt[COL_IDX_W-1:0] - COLS_8[COL_IDX_W-1:0]];
                    end
                end

                ST_RES_STORE: begin
                    if (!m_req_o) begin
                        m_req_o   <= 1'b1;
                        m_we_o    <= 1'b1;
                        m_addr_o  <= res_addr + res_offset;
                        m_wdata_o <= res_buf[res_xfer_cnt[COL_IDX_W-1:0]];
                    end
                    if (m_gnt_i)
                        res_xfer_cnt <= res_xfer_cnt + 8'd1;
                end

                ST_ROW_NEXT: begin
                    row_cnt      <= row_cnt + 8'd1;
                    feed_cnt     <= 8'd0;
                    drain_cnt    <= 16'd0;
                    res_xfer_cnt <= 8'd0;
                    act_word_cnt <= 8'd0;
                end

                ST_DONE: core_done_o <= 1'b1;

                default: ;
            endcase
        end
    end

    integer ri;
    always @(*) begin
        for (ri = 0; ri < ROWS; ri = ri + 1)
            row_in_r[ri] = (state == ST_FEED || state == ST_DRAIN) ?
                           act_buf[ri] : {DATA_W{1'b0}};
    end

    always @(*) begin
        case (paddr[7:0])
            8'h00: prdata = {31'd0, core_start_i};
            8'h04: prdata = {30'd0, core_done_o, state[3]};
            8'h08: prdata = {8'd0, reg_m, reg_k, reg_n};
            8'h10: prdata = wgt_addr;
            8'h14: prdata = act_addr;
            8'h18: prdata = res_addr;
            default: prdata = 32'd0;
        endcase
    end

endmodule
