`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: wave_sampler
// Description: Khoi thu mau song that dung Ping-Pong Simple Dual-Port BRAM (1x RAMB18E1)
//              Ho tro 4 thang Time/div (20 / 10 / 5 / 2 MSa/s), Trigger canh len,
//              Auto-Trigger Timeout 120 us (0% / 100% / OFF) va khoa HOLD.
//////////////////////////////////////////////////////////////////////////////////

module wave_sampler (
    input  wire       clk,            // 100 MHz
    input  wire       rst,
    input  wire       run_en,         // 1: Cap nhat mau (RUN), 0: Dong bang bo nho (HOLD)
    input  wire [1:0] time_sel,       // 00: 2.5us/div, 01: 5us/div, 10: 10us/div, 11: 25us/div
    input  wire       start_vblank,   // Xung bao V-Blank da chot FF tu mien VGA
    input  wire       pwm_signal_in,  // Tin hieu pwm_out that noi bo
    input  wire       rd_clk,         // 25.175 MHz
    input  wire       rd_rst,         // Reset dong bo mien VGA
    input  wire [9:0] rd_addr,        // 0..601 (khung hien thi 600 px + 2 mau bien)
    output reg        rd_data
);
    // Ping-Pong Simple Dual-Port BRAM: 2 bank x 1024x1-bit (1 khoi RAMB18E1, tach biet doc/ghi)
    (* ram_style = "block" *) reg sample_mem [0:2047];

    integer k;
    initial begin
        for (k = 0; k < 2048; k = k + 1)
            sample_mem[k] = 1'b0;
    end

    // Dong bo xung kich V-Blank sang mien 100 MHz
    (* ASYNC_REG = "TRUE" *) reg vb_s0, vb_s1;
    reg vb_s2;

    // Bat canh len tin hieu PWM noi bo (cung mien 100 MHz)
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

    // Giai ma he so chia lay mau theo Time/div (50 px = 1 o luoi)
    reg [5:0] div_max_cfg;
    always @(*) begin
        case (time_sel)
            2'b00: div_max_cfg = 6'd4;  // 50 ns/mau  (20 MSa/s) -> 2.5 us/div
            2'b01: div_max_cfg = 6'd9;  // 100 ns/mau (10 MSa/s) -> 5.0 us/div
            2'b10: div_max_cfg = 6'd19; // 200 ns/mau (5 MSa/s)  -> 10.0 us/div
            2'b11: div_max_cfg = 6'd49; // 500 ns/mau (2 MSa/s)  -> 25.0 us/div
        endcase
    end

    // May trang thai thu 602 mau (0..601): toi da 120 us timeout + 301 us = 421 us << 1366 us V-Blank
    localparam [1:0] S_IDLE      = 2'd0,
                     S_WAIT_TRIG = 2'd1,
                     S_CAPTURE   = 2'd2;

    reg [1:0]  state;
    reg [13:0] trig_timer;  // Timeout 120 us (> 1 chu ky 10 kHz) de Auto-Trigger khi 0% / 100% / OFF
    reg [5:0]  div_max_lat; // Chot he so chia cho tron khung thu mau (chong rach giua khung)
    reg [5:0]  div_cnt;
    reg [9:0]  wr_addr;
    reg        mem_we;
    reg        mem_din;
    reg        wr_bank;     // Bank dang ghi (mien 100 MHz)
    reg        pub_bank;    // Bank da ghi xong va cong bo cho mien VGA doc

    always @(posedge clk) begin
        if (rst) begin
            state       <= S_IDLE;
            trig_timer  <= 14'd0;
            div_max_lat <= 6'd19;
            div_cnt     <= 6'd0;
            wr_addr     <= 10'd0;
            mem_we      <= 1'b0;
            mem_din     <= 1'b0;
            wr_bank     <= 1'b1; // Ghi khung dau tien vao Bank 1 (VGA dang doc Bank 0 sach)
            pub_bank    <= 1'b0;
        end else begin
            mem_we <= 1'b0;
            case (state)
                S_IDLE: begin
                    // Chi thu khung mau moi khi dang o che do RUN (run_en = 1)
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
                            pub_bank <= wr_bank;  // Cong bo bank vua thu xong (sau lan ghi cuoi >= 50 ns)
                            wr_bank  <= ~wr_bank; // Chuyen sang bank con lai cho khung tiep theo
                            state    <= S_IDLE;   // Thu tron 602 mau (0..601)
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

    // Cong ghi dong bo mien 100 MHz (luon ghi vao wr_bank != bank VGA dang doc)
    always @(posedge clk) begin
        if (mem_we)
            sample_mem[{wr_bank, wr_addr}] <= mem_din;
    end

    // Dong bo 1-bit chi so bank cong bo sang mien VGA (2-FF ASYNC_REG)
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

    // Cong doc dong bo BRAM mien 25.175 MHz (do tre 1 chu ky rd_clk, khop pipeline vga_render)
    always @(posedge rd_clk) begin
        rd_data <= sample_mem[{bank_s1, rd_addr}];
    end
endmodule
