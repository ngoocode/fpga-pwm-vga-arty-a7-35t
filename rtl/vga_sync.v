`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.12.2026 12:19:15
// Design Name: 
// Module Name: vga_sync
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


module vga_sync (
    input  wire       clk,          // 25.175 MHz
    input  wire       rst,
    output reg        hsync,
    output reg        vsync,
    output wire       video_on,
    output reg        vblank_trig,
    output reg  [9:0] x_pos,
    output reg  [9:0] y_pos
);
    localparam [9:0] H_DISPLAY = 10'd640, H_FP = 10'd16, H_SYNC = 10'd96, H_BP = 10'd48, H_TOTAL = 10'd800;
    localparam [9:0] V_DISPLAY = 10'd480, V_FP = 10'd10, V_SYNC = 10'd2,  V_BP = 10'd33, V_TOTAL = 10'd525;

    always @(posedge clk) begin
        if (rst) begin
            x_pos <= 10'd0;
            y_pos <= 10'd0;
        end else if (x_pos == H_TOTAL - 10'd1) begin
            x_pos <= 10'd0;
            y_pos <= (y_pos == V_TOTAL - 10'd1) ? 10'd0 : (y_pos + 10'd1);
        end else begin
            x_pos <= x_pos + 10'd1;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            hsync       <= 1'b1;
            vsync       <= 1'b1;
            vblank_trig <= 1'b0;
        end else begin
            hsync       <= ~((x_pos >= H_DISPLAY + H_FP) && (x_pos < H_DISPLAY + H_FP + H_SYNC));
            vsync       <= ~((y_pos >= V_DISPLAY + V_FP) && (y_pos < V_DISPLAY + V_FP + V_SYNC));
            vblank_trig <= (y_pos >= 10'd482) && (y_pos <= 10'd485);
        end
    end

    assign video_on    = (!rst) && (x_pos < H_DISPLAY) && (y_pos < V_DISPLAY);
endmodule
