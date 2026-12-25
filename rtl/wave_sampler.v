`timescale 1ns / 1ps

module wave_sampler (
    input  wire       clk,
    input  wire       rst,
    input  wire       run_en,
    input  wire [1:0] time_sel,
    input  wire       start_vblank,
    input  wire       pwm_signal_in,
    input  wire       rd_clk,
    input  wire       rd_rst,
    input  wire [9:0] rd_addr,
    output reg        rd_data
);

    (* ram_style = "block" *) reg sample_mem [0:2047];

    integer k;
    initial begin
        for (k = 0; k < 2048; k = k + 1)
            sample_mem[k] = 1'b0;
    end

    (* ASYNC_REG = "TRUE" *) reg vb_s0, vb_s1;
    reg vb_s2;

    reg pwm_s0, pwm_d;

    always @(posedge clk) begin
        if (rst) begin
            vb_s0  <= 1'b0; vb_s1 <= 1'b0; vb_s2 <= 1'b0;
            pwm_s0 <= 1'b0; pwm_d <= 1'b0;
        end else begin
            vb_s0  <= start_vblank;
            vb_s1  <= vb_s0;
            vb_s2  <= vb_s1;
            pwm_s0 <= pwm_signal_in;
            pwm_d  <= pwm_s0;
        end
    end

    wire start_pulse = vb_s1 & (~vb_s2);
    wire rising_edge = (~pwm_d) & pwm_s0;

    reg [5:0] div_max_cfg;
    always @(*) begin
        case (time_sel)
            2'b00: div_max_cfg = 6'd4;
            2'b01: div_max_cfg = 6'd9;
            2'b10: div_max_cfg = 6'd19;
            2'b11: div_max_cfg = 6'd49;
        endcase
    end

    localparam [1:0] S_IDLE      = 2'd0,
                     S_WAIT_TRIG = 2'd1,
                     S_CAPTURE   = 2'd2;

    reg [1:0]  state;
    reg [13:0] trig_timer;
    reg [5:0]  div_max_lat;
    reg [5:0]  div_cnt;
    reg [9:0]  wr_addr;
    reg        mem_we;
    reg        mem_din;
    reg        wr_bank;
    reg        pub_bank;

    always @(posedge clk) begin
        if (rst) begin
            state       <= S_IDLE;
            trig_timer  <= 14'd0;
            div_max_lat <= 6'd19;
            div_cnt     <= 6'd0;
            wr_addr     <= 10'd0;
            mem_we      <= 1'b0;
            mem_din     <= 1'b0;
            wr_bank     <= 1'b1;
            pub_bank    <= 1'b0;
        end else begin
            mem_we <= 1'b0;
            case (state)
                S_IDLE: begin

                    if (start_pulse && run_en) begin
                        trig_timer  <= 14'd0;
                        div_max_lat <= div_max_cfg;
                        state       <= S_WAIT_TRIG;
                    end
                end

                S_WAIT_TRIG: begin
                    if (rising_edge || (trig_timer == 14'd12000)) begin
                        wr_addr <= 10'd0;
                        mem_din <= pwm_s0;
                        mem_we  <= 1'b1;
                        div_cnt <= 6'd0;
                        state   <= S_CAPTURE;
                    end else begin
                        trig_timer <= trig_timer + 14'd1;
                    end
                end

                S_CAPTURE: begin
                    if (div_cnt >= div_max_lat) begin
                        div_cnt <= 6'd0;
                        if (wr_addr == 10'd601) begin
                            pub_bank <= wr_bank;
                            wr_bank  <= ~wr_bank;
                            state    <= S_IDLE;
                        end else begin
                            wr_addr <= wr_addr + 10'd1;
                            mem_din <= pwm_s0;
                            mem_we  <= 1'b1;
                        end
                    end else begin
                        div_cnt <= div_cnt + 6'd1;
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end

    always @(posedge clk) begin
        if (mem_we)
            sample_mem[{wr_bank, wr_addr}] <= mem_din;
    end

    (* ASYNC_REG = "TRUE" *) reg bank_s0, bank_s1;
    always @(posedge rd_clk) begin
        if (rd_rst) begin
            bank_s0 <= 1'b0;
            bank_s1 <= 1'b0;
        end else begin
            bank_s0 <= pub_bank;
            bank_s1 <= bank_s0;
        end
    end

    always @(posedge rd_clk) begin
        rd_data <= sample_mem[{bank_s1, rd_addr}];
    end
endmodule
