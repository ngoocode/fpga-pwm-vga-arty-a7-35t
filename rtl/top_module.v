`timescale 1ns / 1ps

module top_module (
    (* X_INTERFACE_IGNORE = "true" *) input  wire sys_clk,
    (* X_INTERFACE_IGNORE = "true" *) input  wire clk_vga,
    (* X_INTERFACE_IGNORE = "true" *) input  wire pll_locked,
    (* X_INTERFACE_IGNORE = "true" *) input  wire sys_rst_n,
    input  wire [3:0] sw,
    input  wire [3:0] btn,
    output wire       pwm_out,
    output wire       pwm_ja,
    output wire [2:0] led_status,
    output wire       vga_hsync,
    output wire       vga_vsync,
    output wire [3:0] vga_r,
    output wire [3:0] vga_g,
    output wire [3:0] vga_b
);

    wire async_rst = ~pll_locked;

    (* ASYNC_REG = "TRUE" *) reg [1:0] rst_sync_100 = 2'b11;
    (* ASYNC_REG = "TRUE" *) reg [1:0] rst_sync_vga = 2'b11;

    always @(posedge sys_clk or posedge async_rst) begin
        if (async_rst) rst_sync_100 <= 2'b11;
        else           rst_sync_100 <= {rst_sync_100[0], 1'b0};
    end
    wire rst_100 = rst_sync_100[1];

    always @(posedge clk_vga or posedge async_rst) begin
        if (async_rst) rst_sync_vga <= 2'b11;
        else           rst_sync_vga <= {rst_sync_vga[0], 1'b0};
    end
    wire rst_vga = rst_sync_vga[1];

    wire [3:0] duty_step;
    wire [6:0] duty_val;
    wire       run_wave;
    wire [1:0] time_sel;
    wire [1:0] freq_sel;
    wire       pwm_en;

    input_ctrl u_input_ctrl (
        .clk       (sys_clk),
        .rst       (rst_100),
        .sw_in     (sw),
        .btn_in    (btn),
        .duty_step (duty_step),
        .duty_val  (duty_val),
        .run_wave  (run_wave),
        .time_sel  (time_sel),
        .freq_sel  (freq_sel),
        .pwm_en    (pwm_en)
    );

    wire pwm_core_sig;

    pwm_gen u_pwm_gen (
        .clk      (sys_clk),
        .rst      (rst_100),
        .pwm_en   (pwm_en),
        .freq_sel (freq_sel),
        .duty_in  (duty_val),
        .pwm_out  (pwm_core_sig)
    );

    assign pwm_out    = pwm_core_sig;
    assign pwm_ja     = pwm_core_sig;
    assign led_status = {pwm_en, freq_sel};

    wire [9:0] status_100m = {time_sel, pwm_en, run_wave, freq_sel, duty_step};
    reg  [9:0] cdc_hold;
    reg        req_tog;
    (* ASYNC_REG = "TRUE" *) reg ack_s0, ack_s1;

    (* ASYNC_REG = "TRUE" *) reg req_s0, req_s1;
    reg        ack_vga;
    reg  [9:0] status_vga;

    always @(posedge sys_clk) begin
        if (rst_100) begin
            cdc_hold <= 10'b10_1_1_11_0000;
            req_tog  <= 1'b0;
            ack_s0   <= 1'b0;
            ack_s1   <= 1'b0;
        end else begin
            ack_s0 <= ack_vga;
            ack_s1 <= ack_s0;
            if ((req_tog == ack_s1) && (status_100m != cdc_hold)) begin
                cdc_hold <= status_100m;
                req_tog  <= ~req_tog;
            end
        end
    end

    always @(posedge clk_vga) begin
        if (rst_vga) begin
            req_s0     <= 1'b0;
            req_s1     <= 1'b0;
            ack_vga    <= 1'b0;
            status_vga <= 10'b10_1_1_11_0000;
        end else begin
            req_s0 <= req_tog;
            req_s1 <= req_s0;
            if (req_s1 != ack_vga) begin
                status_vga <= cdc_hold;
                ack_vga    <= req_s1;
            end
        end
    end

    wire [9:0] x_pos, y_pos;
    wire       video_on;
    wire       vblank_trig;

    vga_sync u_vga_sync (
        .clk         (clk_vga),
        .rst         (rst_vga),
        .hsync       (vga_hsync),
        .vsync       (vga_vsync),
        .video_on    (video_on),
        .vblank_trig (vblank_trig),
        .x_pos       (x_pos),
        .y_pos       (y_pos)
    );

    wire [9:0] sample_rd_addr;
    wire       sample_rd_data;

    wave_sampler u_wave_sampler (
        .clk           (sys_clk),
        .rst           (rst_100),
        .run_en        (run_wave),
        .time_sel      (time_sel),
        .start_vblank  (vblank_trig),
        .pwm_signal_in (pwm_core_sig),
        .rd_clk        (clk_vga),
        .rd_rst        (rst_vga),
        .rd_addr       (sample_rd_addr),
        .rd_data       (sample_rd_data)
    );

    vga_render u_vga_render (
        .clk_vga        (clk_vga),
        .rst            (rst_vga),
        .x_pos          (x_pos),
        .y_pos          (y_pos),
        .video_on       (video_on),
        .status_vga     (status_vga),
        .sample_rd_addr (sample_rd_addr),
        .sample_rd_data (sample_rd_data),
        .vga_r          (vga_r),
        .vga_g          (vga_g),
        .vga_b          (vga_b)
    );

endmodule
