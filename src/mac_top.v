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
    reg [1:0] k_index;
    reg [1:0] state;
    reg busy, done;
    wire start, weight_we, activation_we;
    wire [3:0] weight_addr, activation_addr, result_index;
    wire [1:0] result_byte;
    wire [1:0] result_byte_read = (ui_in[7:6] == 2'b10 && ui_in[5:0] == 6'h04)
                                ? uio_in[1:0] : result_byte;
    wire [7:0] weight_data, activation_data;
    reg [7:0] result_data;
    wire [31:0] acc_out_0, acc_out_1, acc_out_2, acc_out_3;
    wire [7:0] active_value = activations[{row_index, 2'b00} + {2'b00, k_index}];
    wire [7:0] active_weight_0 = weights[{k_index, 2'b00}];
    wire [7:0] active_weight_1 = weights[{k_index, 2'b00} + 1];
    wire [7:0] active_weight_2 = weights[{k_index, 2'b00} + 2];
    wire [7:0] active_weight_3 = weights[{k_index, 2'b00} + 3];
    wire run_cycle = (state == RUN);
    integer i;

    localparam IDLE = 2'd0, RUN = 2'd1, STORE = 2'd2, DONE = 2'd3;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            row_index <= 2'd0;
            k_index <= 2'd0;
            busy <= 1'b0;
            done <= 1'b0;
            for (i = 0; i < 16; i = i + 1) begin
                weights[i] <= 8'd0;
                activations[i] <= 8'd0;
                results[i] <= 32'd0;
            end
        end else if (ena) begin
            if (weight_we)
                weights[weight_addr] <= weight_data;
            if (activation_we)
                activations[activation_addr] <= activation_data;

            case (state)
                IDLE: begin
                    if (start) begin
                        state <= RUN;
                        row_index <= 2'd0;
                        k_index <= 2'd0;
                        busy <= 1'b1;
                        done <= 1'b0;
                    end
                end
                RUN: begin
                    if (k_index == 2'd3) begin
                        state <= STORE;
                        k_index <= 2'd0;
                    end else begin
                        k_index <= k_index + 1'b1;
                    end
                end
                STORE: begin
                    results[{row_index, 2'b00}] <= acc_out_0;
                    results[{row_index, 2'b00} + 1] <= acc_out_1;
                    results[{row_index, 2'b00} + 2] <= acc_out_2;
                    results[{row_index, 2'b00} + 3] <= acc_out_3;
                    if (row_index == 2'd3) begin
                        state <= DONE;
                        busy <= 1'b0;
                        done <= 1'b1;
                    end else begin
                        row_index <= row_index + 1'b1;
                        state <= RUN;
                    end
                end
                DONE: begin
                    if (start) begin
                        state <= RUN;
                        row_index <= 2'd0;
                        k_index <= 2'd0;
                        busy <= 1'b1;
                        done <= 1'b0;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end

    systolic_array u_array (
        .clk(clk), .rst_n(rst_n), .enable(ena && run_cycle),
        .clear_acc(k_index == 2'd0),
        .activation_in(active_value),
        .weight_0(active_weight_0), .weight_1(active_weight_1),
        .weight_2(active_weight_2), .weight_3(active_weight_3),
        .acc_out_0(acc_out_0), .acc_out_1(acc_out_1),
        .acc_out_2(acc_out_2), .acc_out_3(acc_out_3)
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
        .activation_we_o(activation_we), .activation_addr_o(activation_addr),
        .activation_data_o(activation_data), .result_index_o(result_index),
        .result_byte_o(result_byte), .busy_i(busy), .done_i(done)
    );
    assign uio_out = 8'h00;
    assign uio_oe = 8'h00;
endmodule
/* verilator lint_on DECLFILENAME */
