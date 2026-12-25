`timescale 1ns / 1ps

module pwm_gen (
    input  wire       clk,
    input  wire       rst,
    input  wire       pwm_en,
    input  wire [1:0] freq_sel,
    input  wire [6:0] duty_in,
    output reg        pwm_out
);
    reg [6:0] prescale_max;
    reg [6:0] prescale_cnt;
    reg [6:0] pwm_cnt;
    reg [6:0] duty_shadow;
    reg [1:0] freq_shadow;

    always @(*) begin
        case (freq_shadow)
            2'b00: prescale_max = 7'd99;
            2'b01: prescale_max = 7'd39;
            2'b10: prescale_max = 7'd19;
            2'b11: prescale_max = 7'd9;
        endcase
    end

    wire tick_end = (prescale_cnt >= prescale_max);

    always @(posedge clk) begin
        if (rst) begin
            prescale_cnt <= 7'd0;
            pwm_cnt      <= 7'd0;
            duty_shadow  <= 7'd0;
            freq_shadow  <= 2'b11;
            pwm_out      <= 1'b0;
        end else if (!pwm_en) begin
            prescale_cnt <= 7'd0;
            pwm_cnt      <= 7'd0;
            duty_shadow  <= duty_in;
            freq_shadow  <= freq_sel;
            pwm_out      <= 1'b0;
        end else begin
            if (tick_end) begin
                prescale_cnt <= 7'd0;
                if (pwm_cnt == 7'd99) begin
                    pwm_cnt     <= 7'd0;
                    freq_shadow <= freq_sel;
                    duty_shadow <= duty_in;
                end else begin
                    pwm_cnt <= pwm_cnt + 7'd1;
                end
            end else begin
                prescale_cnt <= prescale_cnt + 7'd1;
            end

            pwm_out <= (pwm_cnt < duty_shadow);
        end
    end
endmodule
