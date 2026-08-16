/* verilator lint_off DECLFILENAME */
module tt_um_jegadiswar_sm_minimac (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    reg signed [7:0] weights [0:15];
    reg signed [7:0] activations [0:15];
    reg [31:0] results [0:15];
    reg [1:0] row_index;
    reg [3:0] phase;
    reg [1:0] state;
    reg [31:0] wave_result [0:3];
    reg busy, done;
    wire start, weight_we, activation_we;
    wire [3:0] weight_addr, activation_addr, result_index;
    wire [1:0] result_byte;
    wire [1:0] result_byte_read = (ui_in[7:6] == 2'b10 && ui_in[5:0] == 6'h04)
                                ? uio_in[1:0] : result_byte;
    wire [7:0] weight_data, activation_data;
    reg [7:0] result_data;
    wire [31:0] col_out_0, col_out_1, col_out_2, col_out_3;
    reg [7:0] row_in_0, row_in_1, row_in_2, row_in_3;
    wire [31:0] col_in_0 = 32'd0;
    wire [31:0] col_in_1 = 32'd0;
    wire [31:0] col_in_2 = 32'd0;
    wire [31:0] col_in_3 = 32'd0;
    reg load_wgt;
    integer i;

    localparam IDLE = 2'd0, LOAD_WEIGHTS = 2'd1, SETUP = 2'd2, RUN = 2'd3;

    always @* begin
        row_in_0 = 8'd0; row_in_1 = 8'd0; row_in_2 = 8'd0; row_in_3 = 8'd0;
        load_wgt = 1'b0;
        if (state == LOAD_WEIGHTS) begin
            load_wgt = 1'b1;
        end else if (state == RUN) begin
            // The vertical accumulator is registered.  Inject successive
            // matrix rows one clock apart so each row's product meets the
            // partial sum arriving from the row above.
            if (phase == 4'd0) row_in_0 = activations[{row_index, 2'b00}];
            if (phase == 4'd1) row_in_1 = activations[{row_index, 2'b00} + 1];
            if (phase == 4'd2) row_in_2 = activations[{row_index, 2'b00} + 2];
            if (phase == 4'd3) row_in_3 = activations[{row_index, 2'b00} + 3];
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE; row_index <= 0; phase <= 0;
            busy <= 1'b0; done <= 1'b0;
            for (i = 0; i < 16; i = i + 1) begin
                weights[i] <= 0; activations[i] <= 0; results[i] <= 0;
            end
            for (i = 0; i < 4; i = i + 1) wave_result[i] <= 0;
        end else if (ena) begin
            if (weight_we) weights[weight_addr] <= weight_data;
            if (activation_we) activations[activation_addr] <= activation_data;
            case (state)
                IDLE: begin
                    if (start) begin
                        state <= LOAD_WEIGHTS; busy <= 1'b1; done <= 1'b0;
                        row_index <= 0; phase <= 0;
                    end
                end
                LOAD_WEIGHTS: begin
                    state <= SETUP;
                end
                SETUP: begin
                    state <= RUN; phase <= 0;
                end
                RUN: begin
                    // With four staggered row injections, columns emerge at
                    // phases 6, 8, 10, and 12.
                    if (phase == 4'd6) wave_result[0] <= col_out_0;
                    if (phase == 4'd8) wave_result[1] <= col_out_1;
                    if (phase == 4'd10) wave_result[2] <= col_out_2;
                    if (phase == 4'd12) wave_result[3] <= col_out_3;
                    if (phase == 4'd13) begin
                        results[{row_index, 2'b00}]     <= wave_result[0];
                        results[{row_index, 2'b00} + 1] <= wave_result[1];
                        results[{row_index, 2'b00} + 2] <= wave_result[2];
                        results[{row_index, 2'b00} + 3] <= wave_result[3];
                        if (row_index == 2'd3) begin
                            state <= IDLE; busy <= 1'b0; done <= 1'b1;
                        end else begin
                            row_index <= row_index + 1'b1; phase <= 0;
                        end
                    end else begin
                        phase <= phase + 1'b1;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end

    systolic_array u_array (
        .clk(clk), .rst_n(rst_n), .enable(ena), .load_wgt(load_wgt),
        .row_in_0(row_in_0), .row_in_1(row_in_1), .row_in_2(row_in_2), .row_in_3(row_in_3),
        .w_in_0_0(weights[0]), .w_in_0_1(weights[1]), .w_in_0_2(weights[2]), .w_in_0_3(weights[3]),
        .w_in_1_0(weights[4]), .w_in_1_1(weights[5]), .w_in_1_2(weights[6]), .w_in_1_3(weights[7]),
        .w_in_2_0(weights[8]), .w_in_2_1(weights[9]), .w_in_2_2(weights[10]), .w_in_2_3(weights[11]),
        .w_in_3_0(weights[12]), .w_in_3_1(weights[13]), .w_in_3_2(weights[14]), .w_in_3_3(weights[15]),
        .col_in_0(col_in_0), .col_in_1(col_in_1), .col_in_2(col_in_2), .col_in_3(col_in_3),
        .col_out_0(col_out_0), .col_out_1(col_out_1), .col_out_2(col_out_2), .col_out_3(col_out_3)
    );

    always @* begin
        case (result_byte_read)
            2'd0: result_data = results[result_index][7:0];
            2'd1: result_data = results[result_index][15:8];
            2'd2: result_data = results[result_index][23:16];
            default: result_data = results[result_index][31:24];
        endcase
    end
    mac_regs u_regs (
        .clk(clk), .rst_n(rst_n), .ui_in(ui_in), .uio_in(uio_in), .uo_out(uo_out), .ena(ena),
        .result_data_i(result_data), .start_o(start),
        .weight_we_o(weight_we), .weight_addr_o(weight_addr), .weight_data_o(weight_data),
        .activation_we_o(activation_we), .activation_addr_o(activation_addr), .activation_data_o(activation_data),
        .result_index_o(result_index), .result_byte_o(result_byte), .busy_i(busy), .done_i(done)
    );
    assign uio_out = 8'h00;
    assign uio_oe = 8'h00;
endmodule
/* verilator lint_on DECLFILENAME */
