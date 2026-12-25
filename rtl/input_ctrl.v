`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: input_ctrl
// Description: Loc chong doi dung chung bo chia Tick & giai ma dieu khien (100 MHz)
//   - SW[3:0] : Cong don Duty Cycle (SW0=10%, SW1=20%, SW2=30%, SW3=40% -> 0..100%)
//   - BTN0    : Toggle RUN / HOLD
//   - BTN1    : Doi Time/div (00: 2.5us, 01: 5.0us, 10: 10.0us, 11: 25.0us)
//   - BTN2    : Doi tan so PWM (00: 10kHz, 01: 25kHz, 10: 50kHz, 11: 100kHz)
//   - BTN3    : Toggle PWM ON / OFF
//////////////////////////////////////////////////////////////////////////////////

module input_ctrl (
    input  wire       clk,       // 100 MHz
    input  wire       rst,
    input  wire [3:0] sw_in,
    input  wire [3:0] btn_in,
    output wire [3:0] duty_step,
    output wire [6:0] duty_val,
    output reg        run_wave,
    output reg  [1:0] time_sel,
    output reg  [1:0] freq_sel,
    output reg        pwm_en
);
    // 1. Dong bo 2 tang Flip-Flop cho 8 ngo vao {btn[3:0], sw[3:0]}
    (* ASYNC_REG = "TRUE" *) reg [7:0] sync_0, sync_1;
    always @(posedge clk) begin
        if (rst) begin
            sync_0 <= 8'h00;
            sync_1 <= 8'h00;
        end else begin
            sync_0 <= {btn_in, sw_in};
            sync_1 <= sync_0;
        end
    end

    // 2. Bo tao xung lay mau dung chung 19-bit (chu ky 524,288 xung = 5.24 ms)
    reg [18:0] tick_cnt;
    wire sample_tick = (tick_cnt == 19'h7FFFF);

    always @(posedge clk) begin
        if (rst) tick_cnt <= 19'd0;
        else     tick_cnt <= tick_cnt + 19'd1;
    end

    // 3. Loc chong doi 3 mau lien tiep (~15.7 ms) chi ton 3 FF/kenh
    reg [7:0] sh_0, sh_1, clean_reg;
    reg [3:0] btn_prev;

    integer i;
    always @(posedge clk) begin
        if (rst) begin
            sh_0      <= 8'h00;
            sh_1      <= 8'h00;
            clean_reg <= 8'h00;
            btn_prev  <= 4'h0;
        end else begin
            btn_prev <= clean_reg[7:4];
            if (sample_tick) begin
                sh_0 <= sync_1;
                sh_1 <= sh_0;
                for (i = 0; i < 8; i = i + 1) begin
                    if ((sync_1[i] == sh_0[i]) && (sh_0[i] == sh_1[i]))
                        clean_reg[i] <= sh_1[i];
                end
            end
        end
    end

    wire [3:0] sw_clean  = clean_reg[3:0];
    wire [3:0] btn_pulse = clean_reg[7:4] & (~btn_prev);

    // 4. Quy doi trong so 10-20-30-40% bang dich bit cong (0 bo nhan)
    assign duty_step = (sw_clean[0] ? 4'd1 : 4'd0) +
                       (sw_clean[1] ? 4'd2 : 4'd0) +
                       (sw_clean[2] ? 4'd3 : 4'd0) +
                       (sw_clean[3] ? 4'd4 : 4'd0);
    assign duty_val  = {duty_step, 3'b000} + {2'b00, duty_step, 1'b0}; // duty_step * 10

    // 5. Cap nhat che do van hanh (nang cap nut 3B)
    always @(posedge clk) begin
        if (rst) begin
            run_wave <= 1'b1;   // Mac dinh: RUN
            time_sel <= 2'b10;  // Mac dinh: 10.0 us/div (5 MSa/s)
            freq_sel <= 2'b11;  // Mac dinh: 100 kHz
            pwm_en   <= 1'b1;   // Mac dinh: PWM ON
        end else begin
            if (btn_pulse[0])                    run_wave <= ~run_wave;         // BTN0: Toggle RUN / HOLD
            if (btn_pulse[1] && run_wave && !btn_pulse[0])
                                                 time_sel <= time_sel + 2'd1;   // BTN1: Doi Time/div (khoa khi HOLD)
            if (btn_pulse[2]) freq_sel <= freq_sel + 2'd1;   // BTN2: 10 / 25 / 50 / 100 kHz
            if (btn_pulse[3]) pwm_en   <= ~pwm_en;           // BTN3: Toggle PWM ON / OFF
        end
    end
endmodule
