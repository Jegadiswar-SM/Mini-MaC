module mac_regs (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] ui_in,
    input  wire [7:0] uio_in,
    output reg  [7:0] uo_out,
    input  wire       ena,
    input  wire [7:0] result_data_i,
    output reg        start_o,
    output reg        weight_we_o,
    output reg  [3:0] weight_addr_o,
    output reg  [7:0] weight_data_o,
    output reg        activation_we_o,
    output reg  [3:0] activation_addr_o,
    output reg  [7:0] activation_data_o,
    output reg  [3:0] result_index_o,
    output reg  [1:0] result_byte_o,
    input  wire       busy_i,
    input  wire       done_i
);
    // ui_in[7:6]: 00 idle, 01 write, 10 read. ui_in[5:0] is address.
    // A transaction is sampled on a rising edge while command != 00.
    wire write_strobe = ena && (ui_in[7:6] == 2'b01);
    wire read_cycle   = ena && (ui_in[7:6] == 2'b10);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            start_o          <= 1'b0;
            weight_we_o      <= 1'b0;
            activation_we_o  <= 1'b0;
            weight_addr_o    <= 4'd0;
            activation_addr_o<= 4'd0;
            weight_data_o    <= 8'd0;
            activation_data_o<= 8'd0;
            result_index_o   <= 4'd0;
            result_byte_o    <= 2'd0;
        end else begin
            start_o         <= 1'b0;
            weight_we_o     <= 1'b0;
            activation_we_o <= 1'b0;
            if (write_strobe) begin
                case (ui_in[5:0])
                    6'h00: if (uio_in[0]) start_o <= 1'b1;
                    6'h10: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd0; weight_data_o <= uio_in; end
                    6'h11: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd1; weight_data_o <= uio_in; end
                    6'h12: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd2; weight_data_o <= uio_in; end
                    6'h13: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd3; weight_data_o <= uio_in; end
                    6'h14: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd4; weight_data_o <= uio_in; end
                    6'h15: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd5; weight_data_o <= uio_in; end
                    6'h16: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd6; weight_data_o <= uio_in; end
                    6'h17: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd7; weight_data_o <= uio_in; end
                    6'h18: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd8; weight_data_o <= uio_in; end
                    6'h19: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd9; weight_data_o <= uio_in; end
                    6'h1a: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd10; weight_data_o <= uio_in; end
                    6'h1b: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd11; weight_data_o <= uio_in; end
                    6'h1c: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd12; weight_data_o <= uio_in; end
                    6'h1d: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd13; weight_data_o <= uio_in; end
                    6'h1e: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd14; weight_data_o <= uio_in; end
                    6'h1f: begin weight_we_o <= 1'b1; weight_addr_o <= 4'd15; weight_data_o <= uio_in; end
                    6'h20: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd0; activation_data_o <= uio_in; end
                    6'h21: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd1; activation_data_o <= uio_in; end
                    6'h22: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd2; activation_data_o <= uio_in; end
                    6'h23: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd3; activation_data_o <= uio_in; end
                    6'h24: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd4; activation_data_o <= uio_in; end
                    6'h25: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd5; activation_data_o <= uio_in; end
                    6'h26: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd6; activation_data_o <= uio_in; end
                    6'h27: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd7; activation_data_o <= uio_in; end
                    6'h28: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd8; activation_data_o <= uio_in; end
                    6'h29: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd9; activation_data_o <= uio_in; end
                    6'h2a: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd10; activation_data_o <= uio_in; end
                    6'h2b: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd11; activation_data_o <= uio_in; end
                    6'h2c: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd12; activation_data_o <= uio_in; end
                    6'h2d: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd13; activation_data_o <= uio_in; end
                    6'h2e: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd14; activation_data_o <= uio_in; end
                    6'h2f: begin activation_we_o <= 1'b1; activation_addr_o <= 4'd15; activation_data_o <= uio_in; end
                    6'h02: result_index_o <= uio_in[3:0];
                    6'h03: result_byte_o  <= uio_in[1:0];
                    default: ;
                endcase
            end
        end
    end

    always @* begin
        uo_out = 8'h00;
        if (ena && read_cycle) begin
            case (ui_in[5:0])
                6'h01: uo_out = {6'd0, done_i, busy_i};
                6'h04: uo_out = result_data_i;
                default: uo_out = 8'h00;
            endcase
        end
    end
endmodule
