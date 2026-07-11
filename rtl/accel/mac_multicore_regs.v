module mac_multicore_regs (
    input  wire        clk,
    input  wire        rst_n,

    input  wire [31:0] paddr,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [31:0] pwdata,
    output reg  [31:0] prdata,
    output wire        pready,

    output reg         global_start_o,
    output reg  [1:0]  mode_o,
    output reg  [3:0]  core_en_o,
    input  wire [3:0]  core_done_i,

    output reg  [31:0] base_wgt_addr_o,
    output reg  [31:0] base_act_addr_o,
    output reg  [31:0] base_res_addr_o,
    output reg  [7:0]  dim_m_o,
    output reg  [7:0]  dim_k_o,
    output reg  [7:0]  dim_n_o
);

    assign pready = 1'b1;

    reg sticky_done;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            global_start_o   <= 1'b0;
            mode_o           <= 2'd0;
            core_en_o        <= 4'b1111;
            base_wgt_addr_o  <= 32'h10000000;
            base_act_addr_o  <= 32'h10001000;
            base_res_addr_o  <= 32'h10002000;
            dim_m_o          <= 8'd4;
            dim_k_o          <= 8'd4;
            dim_n_o          <= 8'd4;
            sticky_done      <= 1'b0;
        end else begin
            global_start_o <= 1'b0;

            if (|core_done_i)
                sticky_done <= 1'b1;

            if (psel && penable && pwrite) begin
                case (paddr[7:0])
                    8'h00: begin
                        if (pwdata[0]) begin
                            global_start_o <= 1'b1;
                            sticky_done    <= 1'b0;
                        end
                    end
                    8'h04: if (pwdata[3]) sticky_done <= 1'b0;
                    8'h08: {dim_m_o, dim_k_o, dim_n_o} <= pwdata[23:0];
                    8'h0C: mode_o <= pwdata[1:0];
                    8'h10: core_en_o <= pwdata[3:0];
                    8'h20: base_wgt_addr_o <= pwdata;
                    8'h24: base_act_addr_o <= pwdata;
                    8'h28: base_res_addr_o <= pwdata;
                    default: ;
                endcase
            end
        end
    end

    always @(*) begin
        case (paddr[7:0])
            8'h00: prdata = {30'd0, sticky_done, global_start_o};
            8'h04: prdata = {28'd0, core_done_i};
            8'h08: prdata = {8'd0, dim_m_o, dim_k_o, dim_n_o};
            8'h0C: prdata = {30'd0, mode_o};
            8'h10: prdata = {28'd0, core_en_o};
            8'h20: prdata = base_wgt_addr_o;
            8'h24: prdata = base_act_addr_o;
            8'h28: prdata = base_res_addr_o;
            default: prdata = 32'h0;
        endcase
    end

endmodule
