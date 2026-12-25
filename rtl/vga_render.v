`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: vga_render
// Description: Ket xuat man hinh Oscilloscope 640x480 phong cach toi gian (Minimalist):
//   - Khoa Trigger dung im theo luoi chia o (khong cuon ngang)
//   - Bang mau tinh gon: Nen den, luoi xam trung tinh, chu trang-xam, song xanh la noi bat
//   - Top HUD 1 dong: DUTY %, 4 o tan so (10K/25K/50K/100K), 2 khung trang thai (RUN/HOLD, ON/OFF)
//   - Bottom bar: FREQ, TIME/DIV, TRIG: RISE, OUT: JA0 (bo thanh bar Duty & bo AMP 3.3V)
//////////////////////////////////////////////////////////////////////////////////

module vga_render (
    input  wire       clk_vga,         // 25.175 MHz
    input  wire       rst,
    input  wire [9:0] x_pos,
    input  wire [9:0] y_pos,
    input  wire       video_on,
    input  wire [9:0] status_vga,      // {time_sel[1:0], en, run, freq[1:0], duty_step[3:0]}
    output wire [9:0] sample_rd_addr,
    input  wire       sample_rd_data,
    output reg  [3:0] vga_r,
    output reg  [3:0] vga_g,
    output reg  [3:0] vga_b
);
    wire [3:0] duty_step = status_vga[3:0];
    wire [1:0] freq_vga  = status_vga[5:4];
    wire       run_vga   = status_vga[6];
    wire       en_vga    = status_vga[7];
    wire [1:0] time_vga  = status_vga[9:8];

    // 1. Doc mau song truc tiep khoa theo Trigger (khong cuon ngang)
    // Doc truoc 3 xung (tu x_pos = 17) de cung cap du s_prev, s_curr, s_next tai x_pos = 20
    wire [9:0] fetch_idx = (x_pos >= 10'd17 && x_pos < 10'd619) ? (x_pos - 10'd17) : 10'd0;
    assign sample_rd_addr = fetch_idx;

    reg s_prev, s_curr;
    (* DONT_TOUCH = "TRUE" *) reg s_next;
    always @(posedge clk_vga) begin
        if (rst) begin
            s_prev <= 1'b0;
            s_curr <= 1'b0;
            s_next <= 1'b0;
        end else if (x_pos == 10'd19) begin
            s_prev <= s_next;
            s_curr <= s_next;          // Mau [0] khop dung x_pos = 20 (canh len Trigger)
            s_next <= sample_rd_data;  // Mau [1] khop dung x_pos = 20
        end else begin
            s_prev <= s_curr;
            s_curr <= s_next;
            s_next <= sample_rd_data;
        end
    end

    // 2. Thanh dieu khien tren cung 1 hang gon sach (Y = 25..48)
    wire in_hdr_box = (y_pos >= 10'd25 && y_pos <= 10'd48);

    // 2.1 4 o tan so (10K / 25K / 50K / 100K), rong 44px, cach nhau 4px (X = 248..435)
    wire f_box0   = in_hdr_box && (x_pos >= 10'd248 && x_pos < 10'd292);
    wire f_box1   = in_hdr_box && (x_pos >= 10'd296 && x_pos < 10'd340);
    wire f_box2   = in_hdr_box && (x_pos >= 10'd344 && x_pos < 10'd388);
    wire f_box3   = in_hdr_box && (x_pos >= 10'd392 && x_pos < 10'd436);
    wire f_active = (f_box0 && freq_vga == 2'd0) || (f_box1 && freq_vga == 2'd1) ||
                    (f_box2 && freq_vga == 2'd2) || (f_box3 && freq_vga == 2'd3);
    wire f_any    = f_box0 || f_box1 || f_box2 || f_box3;
    wire f_border = f_any && (y_pos == 10'd25 || y_pos == 10'd48 ||
                              x_pos == 10'd248 || x_pos == 10'd291 ||
                              x_pos == 10'd296 || x_pos == 10'd339 ||
                              x_pos == 10'd344 || x_pos == 10'd387 ||
                              x_pos == 10'd392 || x_pos == 10'd435);

    // 2.2 2 khung trang thai dang vien manh (RUN/HOLD & ON/OFF), rong 48px (X = 516..619)
    wire lamp_run    = in_hdr_box && (x_pos >= 10'd516 && x_pos < 10'd564);
    wire lamp_en     = in_hdr_box && (x_pos >= 10'd572 && x_pos < 10'd620);
    wire lamp_run_bd = lamp_run && (y_pos == 10'd25 || y_pos == 10'd48 || x_pos == 10'd516 || x_pos == 10'd563);
    wire lamp_en_bd  = lamp_en  && (y_pos == 10'd25 || y_pos == 10'd48 || x_pos == 10'd572 || x_pos == 10'd619);

    // 2.3 Cham tron nhip song (~1.9 Hz) ben trai khung RUN khi dang lay mau truc tiep
    reg [4:0] frame_cnt;
    always @(posedge clk_vga) begin
        if (rst || !run_vga)
            frame_cnt <= 5'd0;
        else if (x_pos == 10'd0 && y_pos == 10'd480)
            frame_cnt <= frame_cnt + 5'd1;
    end
    wire live_dot_box = (x_pos >= 10'd502 && x_pos <= 10'd507) && (y_pos >= 10'd34 && y_pos <= 10'd39);
    wire live_dot_cor = (x_pos == 10'd502 || x_pos == 10'd507) && (y_pos == 10'd34 || y_pos == 10'd39);
    wire live_dot     = run_vga && (!frame_cnt[4]) && live_dot_box && (!live_dot_cor);

    // 3. Khung luoi Oscilloscope (X = 20..619 [12 o x 50px], Y = 72..431 [6 o x 60px])
    localparam [9:0] X_START = 10'd20, X_END = 10'd620;
    localparam [9:0] Y_TOP   = 10'd72, Y_BOT = 10'd432;
    localparam [9:0] Y_HIGH  = 10'd132, Y_LOW = 10'd372;

    wire in_scope = (x_pos >= X_START && x_pos < X_END) && (y_pos >= Y_TOP && y_pos < Y_BOT);
    wire [9:0] rx = x_pos - X_START;
    wire [9:0] ry = y_pos - Y_TOP;

    wire scope_border = in_scope && (rx == 10'd0 || rx == 10'd599 || ry == 10'd0 || ry == 10'd359);

    // Truc tam co cham + vach chia phu (tick marks) moi 10px ngang / 30px doc
    wire [9:0] y_from_center = (ry >= 10'd180) ? (ry - 10'd180) : (10'd180 - ry);
    wire [9:0] x_from_center = (rx >= 10'd300) ? (rx - 10'd300) : (10'd300 - rx);

    wire x_sub_tick = (rx == 10'd10  || rx == 10'd20  || rx == 10'd30  || rx == 10'd40  ||
                       rx == 10'd60  || rx == 10'd70  || rx == 10'd80  || rx == 10'd90  ||
                       rx == 10'd110 || rx == 10'd120 || rx == 10'd130 || rx == 10'd140 ||
                       rx == 10'd160 || rx == 10'd170 || rx == 10'd180 || rx == 10'd190 ||
                       rx == 10'd210 || rx == 10'd220 || rx == 10'd230 || rx == 10'd240 ||
                       rx == 10'd260 || rx == 10'd270 || rx == 10'd280 || rx == 10'd290 ||
                       rx == 10'd310 || rx == 10'd320 || rx == 10'd330 || rx == 10'd340 ||
                       rx == 10'd360 || rx == 10'd370 || rx == 10'd380 || rx == 10'd390 ||
                       rx == 10'd410 || rx == 10'd420 || rx == 10'd430 || rx == 10'd440 ||
                       rx == 10'd460 || rx == 10'd470 || rx == 10'd480 || rx == 10'd490 ||
                       rx == 10'd510 || rx == 10'd520 || rx == 10'd530 || rx == 10'd540 ||
                       rx == 10'd560 || rx == 10'd570 || rx == 10'd580 || rx == 10'd590);

    wire center_axis = in_scope && (
                           (rx == 10'd300 && (ry[0] == 1'b0)) ||
                           (ry == 10'd180 && (rx[0] == 1'b0)) ||
                           (x_sub_tick && (y_from_center <= 10'd2)) ||
                           ((ry == 10'd30 || ry == 10'd90 || ry == 10'd150 || ry == 10'd210 ||
                             ry == 10'd270 || ry == 10'd330) && (x_from_center <= 10'd2))
                       );

    wire grid_line   = in_scope && (
                           ((rx == 10'd50  || rx == 10'd100 || rx == 10'd150 || rx == 10'd200 ||
                             rx == 10'd250 || rx == 10'd350 || rx == 10'd400 || rx == 10'd450 ||
                             rx == 10'd500 || rx == 10'd550) && (ry[1:0] == 2'b00)) ||
                           ((ry == 10'd60  || ry == 10'd120 || ry == 10'd240 || ry == 10'd300) &&
                            (rx[1:0] == 2'b00))
                       );

    // Mui ten Trigger mau trang xam ben mep trai khung song (X = 12..17, Y = 247..257)
    wire [9:0] trig_dy = (y_pos >= 10'd252) ? (y_pos - 10'd252) : (10'd252 - y_pos);
    wire trig_arrow = (x_pos >= 10'd12 && x_pos <= 10'd17) && (trig_dy <= (10'd17 - x_pos));

    // Ve song net ngang 2px + suon dung 2px doi xung
    wire wave_high =  s_curr && (y_pos == Y_HIGH || y_pos == Y_HIGH + 10'd1);
    wire wave_low  = ~s_curr && (y_pos == Y_LOW  || y_pos == Y_LOW  + 10'd1);
    wire wave_edge = ((s_curr != s_prev) || (s_curr != s_next)) &&
                     (y_pos >= Y_HIGH && y_pos <= Y_LOW + 10'd1);
    wire is_wave   = in_scope && !scope_border && (wave_high || wave_low || wave_edge);

    // 4. Bo ket xuat chu & so OSD (dung chung 1 khoi osd_font duy nhat)
    reg [6:0] font_char;
    reg [2:0] font_row;
    reg [2:0] font_col;
    reg [2:0] osd_color; // 0: tat, 1: trang, 2: xam nhan, 3: den, 4: xam tat, 5: xanh RUN, 6: cam HOLD, 7: do OFF

    // Tach chu so Duty % (0..100%)
    wire [6:0] duty_d2 = (duty_step == 4'd10) ? 7'd49 : 7'd32; // '1' hoac ' '
    wire [6:0] duty_d1 = (duty_step == 4'd10) ? 7'd48 :
                         (duty_step == 4'd0)  ? 7'd32 : (7'd48 + {3'b000, duty_step});
    wire [6:0] duty_d0 = 7'd48; // '0'

    // Can giua dong cho "RUN"/"HOLD" va "ON"/"OFF"
    wire [9:0] rn_x0 = run_vga ? 10'd528 : 10'd524;
    wire [9:0] rn_x1 = run_vga ? 10'd552 : 10'd556;
    wire [9:0] en_x0 = en_vga  ? 10'd588 : 10'd584;
    wire [9:0] en_x1 = en_vga  ? 10'd604 : 10'd608;

    // Cac vung chu OSD (khong chong lan)
    wire in_duty_title = (y_pos >= 10'd29 && y_pos < 10'd45) && (x_pos >= 10'd20  && x_pos < 10'd164); // 9 ky tu x 16px (2x)
    wire in_hdr_txt_y  = (y_pos >= 10'd33 && y_pos < 10'd41);
    wire in_f0_txt     = in_hdr_txt_y && (x_pos >= 10'd258 && x_pos < 10'd282); // "10K"
    wire in_f1_txt     = in_hdr_txt_y && (x_pos >= 10'd306 && x_pos < 10'd330); // "25K"
    wire in_f2_txt     = in_hdr_txt_y && (x_pos >= 10'd354 && x_pos < 10'd378); // "50K"
    wire in_f3_txt     = in_hdr_txt_y && (x_pos >= 10'd398 && x_pos < 10'd430); // "100K"
    wire in_run_txt    = in_hdr_txt_y && (x_pos >= rn_x0  && x_pos < rn_x1);
    wire in_en_txt     = in_hdr_txt_y && (x_pos >= en_x0  && x_pos < en_x1);
    wire in_bot_txt    = (y_pos >= 10'd450 && y_pos < 10'd458) && (x_pos >= 10'd84 && x_pos < 10'd556); // 59 ky tu x 8px

    wire [9:0] dt_dx   = x_pos - 10'd20;
    wire [9:0] dt_dy   = y_pos - 10'd29;
    wire [9:0] hdr_dy  = y_pos - 10'd33;
    wire [9:0] f0_dx   = x_pos - 10'd258;
    wire [9:0] f1_dx   = x_pos - 10'd306;
    wire [9:0] f2_dx   = x_pos - 10'd354;
    wire [9:0] f3_dx   = x_pos - 10'd398;
    wire [9:0] rn_dx   = x_pos - rn_x0;
    wire [9:0] en_dx   = x_pos - en_x0;
    wire [9:0] bt_dx   = x_pos - 10'd84;
    wire [9:0] bt_dy   = y_pos - 10'd450;
    wire [6:0] bt_idx  = bt_dx[9:3]; // 0..58

    always @(*) begin
        font_char = 7'd32;
        font_row  = 3'd0;
        font_col  = 3'd0;
        osd_color = 3'd0;

        if (in_duty_title) begin
            // "DUTY: 30%" phong to 2x (16x16)
            font_row = dt_dy[3:1];
            font_col = dt_dx[3:1];
            case (dt_dx[7:4])
                4'd0: begin font_char = 7'd68;   osd_color = 3'd2; end // 'D'
                4'd1: begin font_char = 7'd85;   osd_color = 3'd2; end // 'U'
                4'd2: begin font_char = 7'd84;   osd_color = 3'd2; end // 'T'
                4'd3: begin font_char = 7'd89;   osd_color = 3'd2; end // 'Y'
                4'd4: begin font_char = 7'd58;   osd_color = 3'd2; end // ':'
                4'd5: begin font_char = duty_d2; osd_color = 3'd1; end
                4'd6: begin font_char = duty_d1; osd_color = 3'd1; end
                4'd7: begin font_char = duty_d0; osd_color = 3'd1; end
                4'd8: begin font_char = 7'd37;   osd_color = 3'd1; end // '%'
                default: font_char = 7'd32;
            endcase
        end else if (in_f0_txt) begin
            font_row  = hdr_dy[2:0];
            font_col  = f0_dx[2:0];
            osd_color = (freq_vga == 2'd0) ? 3'd3 : 3'd4;
            case (f0_dx[4:3])
                2'd0: font_char = 7'd49; // '1'
                2'd1: font_char = 7'd48; // '0'
                2'd2: font_char = 7'd75; // 'K'
                default: font_char = 7'd32;
            endcase
        end else if (in_f1_txt) begin
            font_row  = hdr_dy[2:0];
            font_col  = f1_dx[2:0];
            osd_color = (freq_vga == 2'd1) ? 3'd3 : 3'd4;
            case (f1_dx[4:3])
                2'd0: font_char = 7'd50; // '2'
                2'd1: font_char = 7'd53; // '5'
                2'd2: font_char = 7'd75; // 'K'
                default: font_char = 7'd32;
            endcase
        end else if (in_f2_txt) begin
            font_row  = hdr_dy[2:0];
            font_col  = f2_dx[2:0];
            osd_color = (freq_vga == 2'd2) ? 3'd3 : 3'd4;
            case (f2_dx[4:3])
                2'd0: font_char = 7'd53; // '5'
                2'd1: font_char = 7'd48; // '0'
                2'd2: font_char = 7'd75; // 'K'
                default: font_char = 7'd32;
            endcase
        end else if (in_f3_txt) begin
            font_row  = hdr_dy[2:0];
            font_col  = f3_dx[2:0];
            osd_color = (freq_vga == 2'd3) ? 3'd3 : 3'd4;
            case (f3_dx[4:3])
                2'd0: font_char = 7'd49; // '1'
                2'd1: font_char = 7'd48; // '0'
                2'd2: font_char = 7'd48; // '0'
                2'd3: font_char = 7'd75; // 'K'
            endcase
        end else if (in_run_txt) begin
            font_row  = hdr_dy[2:0];
            font_col  = rn_dx[2:0];
            osd_color = run_vga ? 3'd5 : 3'd6;
            if (run_vga) begin
                case (rn_dx[4:3])
                    2'd0: font_char = 7'd82; // 'R'
                    2'd1: font_char = 7'd85; // 'U'
                    2'd2: font_char = 7'd78; // 'N'
                    default: font_char = 7'd32;
                endcase
            end else begin
                case (rn_dx[4:3])
                    2'd0: font_char = 7'd72; // 'H'
                    2'd1: font_char = 7'd79; // 'O'
                    2'd2: font_char = 7'd76; // 'L'
                    2'd3: font_char = 7'd68; // 'D'
                endcase
            end
        end else if (in_en_txt) begin
            font_row  = hdr_dy[2:0];
            font_col  = en_dx[2:0];
            osd_color = en_vga ? 3'd1 : 3'd7;
            if (en_vga) begin
                case (en_dx[4:3])
                    2'd0: font_char = 7'd79; // 'O'
                    2'd1: font_char = 7'd78; // 'N'
                    default: font_char = 7'd32;
                endcase
            end else begin
                case (en_dx[4:3])
                    2'd0: font_char = 7'd79; // 'O'
                    2'd1: font_char = 7'd70; // 'F'
                    2'd2: font_char = 7'd70; // 'F'
                    default: font_char = 7'd32;
                endcase
            end
        end else if (in_bot_txt) begin
            // "FREQ: 10 KHZ    TIME:25.0 US/DIV    TRIG: RISE    OUT: JA0"
            font_row = bt_dy[2:0];
            font_col = bt_dx[2:0];
            case (bt_idx)
                // FREQ: (0..4)
                7'd0:  begin font_char = 7'd70; osd_color = 3'd2; end // 'F'
                7'd1:  begin font_char = 7'd82; osd_color = 3'd2; end // 'R'
                7'd2:  begin font_char = 7'd69; osd_color = 3'd2; end // 'E'
                7'd3:  begin font_char = 7'd81; osd_color = 3'd2; end // 'Q'
                7'd4:  begin font_char = 7'd58; osd_color = 3'd2; end // ':'
                // Gia tri tan so (5..11) mau trang
                7'd5:  begin
                    osd_color = 3'd1;
                    font_char = (freq_vga == 2'd3) ? 7'd49 : 7'd32;
                end
                7'd6:  begin
                    osd_color = 3'd1;
                    case (freq_vga)
                        2'd0: font_char = 7'd49; // '1'
                        2'd1: font_char = 7'd50; // '2'
                        2'd2: font_char = 7'd53; // '5'
                        2'd3: font_char = 7'd48; // '0'
                    endcase
                end
                7'd7:  begin
                    osd_color = 3'd1;
                    font_char = (freq_vga == 2'd1) ? 7'd53 : 7'd48;
                end
                7'd8:  begin font_char = 7'd32; osd_color = 3'd1; end // ' '
                7'd9:  begin font_char = 7'd75; osd_color = 3'd1; end // 'K'
                7'd10: begin font_char = 7'd72; osd_color = 3'd1; end // 'H'
                7'd11: begin font_char = 7'd90; osd_color = 3'd1; end // 'Z'

                // TIME: (16..20)
                7'd16: begin font_char = 7'd84; osd_color = 3'd2; end // 'T'
                7'd17: begin font_char = 7'd73; osd_color = 3'd2; end // 'I'
                7'd18: begin font_char = 7'd77; osd_color = 3'd2; end // 'M'
                7'd19: begin font_char = 7'd69; osd_color = 3'd2; end // 'E'
                7'd20: begin font_char = 7'd58; osd_color = 3'd2; end // ':'
                // Gia tri Time/div (21..31) mau trang
                7'd21: begin
                    osd_color = 3'd1;
                    case (time_vga)
                        2'd0: font_char = 7'd32; // ' '
                        2'd1: font_char = 7'd32; // ' '
                        2'd2: font_char = 7'd49; // '1'
                        2'd3: font_char = 7'd50; // '2'
                    endcase
                end
                7'd22: begin
                    osd_color = 3'd1;
                    case (time_vga)
                        2'd0: font_char = 7'd50; // '2'
                        2'd1: font_char = 7'd53; // '5'
                        2'd2: font_char = 7'd48; // '0'
                        2'd3: font_char = 7'd53; // '5'
                    endcase
                end
                7'd23: begin font_char = 7'd46; osd_color = 3'd1; end // '.'
                7'd24: begin
                    osd_color = 3'd1;
                    font_char = (time_vga == 2'd0) ? 7'd53 : 7'd48;
                end
                7'd25: begin font_char = 7'd32; osd_color = 3'd1; end // ' '
                7'd26: begin font_char = 7'd85; osd_color = 3'd1; end // 'U'
                7'd27: begin font_char = 7'd83; osd_color = 3'd1; end // 'S'
                7'd28: begin font_char = 7'd47; osd_color = 3'd1; end // '/'
                7'd29: begin font_char = 7'd68; osd_color = 3'd1; end // 'D'
                7'd30: begin font_char = 7'd73; osd_color = 3'd1; end // 'I'
                7'd31: begin font_char = 7'd86; osd_color = 3'd1; end // 'V'

                // TRIG: RISE (36..45)
                7'd36: begin font_char = 7'd84; osd_color = 3'd2; end // 'T'
                7'd37: begin font_char = 7'd82; osd_color = 3'd2; end // 'R'
                7'd38: begin font_char = 7'd73; osd_color = 3'd2; end // 'I'
                7'd39: begin font_char = 7'd71; osd_color = 3'd2; end // 'G'
                7'd40: begin font_char = 7'd58; osd_color = 3'd2; end // ':'
                7'd41: begin font_char = 7'd32; osd_color = 3'd1; end // ' '
                7'd42: begin font_char = 7'd82; osd_color = 3'd1; end // 'R'
                7'd43: begin font_char = 7'd73; osd_color = 3'd1; end // 'I'
                7'd44: begin font_char = 7'd83; osd_color = 3'd1; end // 'S'
                7'd45: begin font_char = 7'd69; osd_color = 3'd1; end // 'E'

                // OUT: JA0 (50..57)
                7'd50: begin font_char = 7'd79; osd_color = 3'd2; end // 'O'
                7'd51: begin font_char = 7'd85; osd_color = 3'd2; end // 'U'
                7'd52: begin font_char = 7'd84; osd_color = 3'd2; end // 'T'
                7'd53: begin font_char = 7'd58; osd_color = 3'd2; end // ':'
                7'd54: begin font_char = 7'd32; osd_color = 3'd1; end // ' '
                7'd55: begin font_char = 7'd74; osd_color = 3'd1; end // 'J'
                7'd56: begin font_char = 7'd65; osd_color = 3'd1; end // 'A'
                7'd57: begin font_char = 7'd48; osd_color = 3'd1; end // '0'

                default: begin font_char = 7'd32; osd_color = 3'd0; end
            endcase
        end
    end

    wire [7:0] font_pixels;
    osd_font u_osd_font (
        .char_code (font_char),
        .row       (font_row),
        .pixels    (font_pixels)
    );

    wire osd_px = (osd_color != 3'd0) && font_pixels[3'd7 - font_col];

    // 5. Xuat mau RGB 12-bit (Bang mau toi gian, sach se)
    always @(posedge clk_vga) begin
        if (rst || !video_on) begin
            vga_r <= 4'h0; vga_g <= 4'h0; vga_b <= 4'h0;
        end else if (osd_px) begin
            case (osd_color)
                3'd1: begin vga_r <= 4'hF; vga_g <= 4'hF; vga_b <= 4'hF; end // Trang sang (gia tri)
                3'd2: begin vga_r <= 4'h8; vga_g <= 4'h9; vga_b <= 4'h9; end // Xam nhan
                3'd3: begin vga_r <= 4'h0; vga_g <= 4'h0; vga_b <= 4'h0; end // Den (chu trong o active)
                3'd4: begin vga_r <= 4'h7; vga_g <= 4'h8; vga_b <= 4'h8; end // Xam mo (o chua chon)
                3'd5: begin vga_r <= 4'h2; vga_g <= 4'hE; vga_b <= 4'h4; end // Xanh la (chu RUN)
                3'd6: begin vga_r <= 4'hF; vga_g <= 4'hA; vga_b <= 4'h2; end // Cam diu (chu HOLD)
                3'd7: begin vga_r <= 4'hF; vga_g <= 4'h5; vga_b <= 4'h5; end // Do diu (chu OFF)
                default: begin vga_r <= 4'hF; vga_g <= 4'hF; vga_b <= 4'hF; end
            endcase
        end else if (is_wave) begin
            if (run_vga) begin vga_r <= 4'h1; vga_g <= 4'hF; vga_b <= 4'h3; end // Song song (RUN): xanh la
            else         begin vga_r <= 4'hF; vga_g <= 4'hA; vga_b <= 4'h2; end // Song dong bang (HOLD): vang cam
        end else if (live_dot) begin
            vga_r <= 4'h2; vga_g <= 4'hF; vga_b <= 4'h4; // Cham xanh nhap nhay canh khung RUN
        end else if (trig_arrow) begin
            vga_r <= 4'hB; vga_g <= 4'hC; vga_b <= 4'hC; // Mui ten Trigger trang xam
        end else if (scope_border) begin
            vga_r <= 4'h5; vga_g <= 4'h6; vga_b <= 4'h6; // Vien khung xam tinh te
        end else if (center_axis) begin
            vga_r <= 4'h3; vga_g <= 4'h4; vga_b <= 4'h4; // Truc tam + vach chia phu
        end else if (grid_line) begin
            vga_r <= 4'h2; vga_g <= 4'h2; vga_b <= 4'h3; // Luoi chia o xam nhe
        end else if (f_border) begin
            vga_r <= f_active ? 4'hF : 4'h4;
            vga_g <= f_active ? 4'hF : 4'h4;
            vga_b <= f_active ? 4'hF : 4'h5;
        end else if (f_active) begin
            vga_r <= 4'hD; vga_g <= 4'hE; vga_b <= 4'hE; // O tan so dang chon: trang bac
        end else if (f_any) begin
            vga_r <= 4'h1; vga_g <= 4'h1; vga_b <= 4'h2; // O tan so tat: nen toi
        end else if (lamp_run_bd) begin
            if (run_vga) begin vga_r <= 4'h2; vga_g <= 4'hD; vga_b <= 4'h4; end
            else         begin vga_r <= 4'hE; vga_g <= 4'h9; vga_b <= 4'h1; end
        end else if (lamp_run) begin
            if (run_vga) begin vga_r <= 4'h0; vga_g <= 4'h2; vga_b <= 4'h1; end
            else         begin vga_r <= 4'h3; vga_g <= 4'h2; vga_b <= 4'h0; end
        end else if (lamp_en_bd) begin
            if (en_vga)  begin vga_r <= 4'hB; vga_g <= 4'hC; vga_b <= 4'hC; end
            else         begin vga_r <= 4'hE; vga_g <= 4'h3; vga_b <= 4'h3; end
        end else if (lamp_en) begin
            if (en_vga)  begin vga_r <= 4'h1; vga_g <= 4'h2; vga_b <= 4'h2; end
            else         begin vga_r <= 4'h3; vga_g <= 4'h0; vga_b <= 4'h0; end
        end else begin
            vga_r <= 4'h0; vga_g <= 4'h0; vga_b <= 4'h0;
        end
    end
endmodule
