`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.12.2026 12:17:56
// Design Name: 
// Module Name: pwm_gen
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module pwm_gen (
    input  wire       clk,       // 100.000 MHz
    input  wire       rst,
    input  wire       pwm_en,
    input  wire [1:0] freq_sel,  // 00: 10kHz, 01: 25kHz, 10: 50kHz, 11: 100kHz
    input  wire [6:0] duty_in,   // 0..100 (%)
    output reg        pwm_out
);
    reg [6:0] prescale_max;
    reg [6:0] prescale_cnt;
    reg [6:0] pwm_cnt;           // ??m chu?n 100 b??c (0..99)
    reg [6:0] duty_shadow;
    reg [1:0] freq_shadow;       // Thanh ghi ??m ch?ng rách xung gi?a chu k?

    always @(*) begin
        case (freq_shadow)
            2'b00: prescale_max = 7'd99; // 100 MHz / (100 * 100) = 10 kHz
            2'b01: prescale_max = 7'd39; // 100 MHz / (40  * 100) = 25 kHz
            2'b10: prescale_max = 7'd19; // 100 MHz / (20  * 100) = 50 kHz
            2'b11: prescale_max = 7'd9;  // 100 MHz / (10  * 100) = 100 kHz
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
                    duty_shadow <= duty_in; // Ch? c?p nh?t ng??ng m?i ?úng cu?i chu k?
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
