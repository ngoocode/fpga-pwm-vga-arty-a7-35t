`timescale 1ns / 1ps

module tb_pwm_vga_system;

    reg         sys_clk       = 1'b0;
    reg         sys_rst_n     = 1'b0;

    wire  [1:0] freq_sel;
    wire  [6:0] prescale_max;
    wire  [6:0] duty_in;
    wire  [6:0] duty_shadow;
    wire  [6:0] pwm_cnt;
    wire        pwm_out;
    wire        pwm_ja;
    reg   [7:0] meas_freq_khz = 8'd0;
    reg   [7:0] meas_duty_pct = 8'd0;

    reg   [3:0] sw            = 4'b0000;
    reg   [3:0] btn           = 4'b0000;
    wire  [2:0] led_status;

    reg         clk_vga       = 1'b0;
    reg         pll_locked    = 1'b0;
    wire        vga_hsync;
    wire        vga_vsync;
    wire  [3:0] vga_r;
    wire  [3:0] vga_g;
    wire  [3:0] vga_b;

    always #5.000 sys_clk = ~sys_clk;
    initial begin
        #1.730;
        forever #19.8625 clk_vga = ~clk_vga;
    end

    top_module u_dut (
        .sys_clk    (sys_clk),
        .clk_vga    (clk_vga),
        .pll_locked (pll_locked),
        .sys_rst_n  (sys_rst_n),
        .sw         (sw),
        .btn        (btn),
        .pwm_out    (pwm_out),
        .pwm_ja     (pwm_ja),
        .led_status (led_status),
        .vga_hsync  (vga_hsync),
        .vga_vsync  (vga_vsync),
        .vga_r      (vga_r),
        .vga_g      (vga_g),
        .vga_b      (vga_b)
    );

    assign freq_sel     = u_dut.u_pwm_gen.freq_sel;
    assign prescale_max = u_dut.u_pwm_gen.prescale_max;
    assign duty_in      = u_dut.u_pwm_gen.duty_in;
    assign duty_shadow  = u_dut.u_pwm_gen.duty_shadow;
    assign pwm_cnt      = u_dut.u_pwm_gen.pwm_cnt;

    always @(posedge sys_clk) begin : pwm_realtime_monitor
        reg        mon_prev;
        reg        mon_armed;
        reg [15:0] mon_per;
        reg [15:0] mon_high;
        reg [15:0] mon_flat;
        if (!pll_locked) begin
            mon_prev      <= 1'b0;
            mon_armed     <= 1'b0;
            mon_per       <= 16'd0;
            mon_high      <= 16'd0;
            mon_flat      <= 16'd0;
            meas_freq_khz <= 8'd0;
            meas_duty_pct <= 8'd0;
        end else begin
            mon_prev <= pwm_out;
            if (!mon_prev && pwm_out) begin
                if (mon_armed && mon_per > 16'd0) begin
                    meas_duty_pct <= (mon_high * 100 + (mon_per >> 1)) / mon_per;
                    meas_freq_khz <= (100000 + (mon_per >> 1)) / mon_per;
                end
                mon_armed <= 1'b1;
                mon_per   <= 16'd1;
                mon_high  <= 16'd1;
                mon_flat  <= 16'd0;
            end else begin
                if (mon_armed) begin
                    mon_per <= mon_per + 16'd1;
                    if (pwm_out) mon_high <= mon_high + 16'd1;
                end
                if (pwm_out == mon_prev) begin
                    if (mon_flat >= 16'd15000) begin
                        meas_freq_khz <= 8'd0;
                        meas_duty_pct <= pwm_out ? 8'd100 : 8'd0;
                        mon_armed     <= 1'b0;
                    end else begin
                        mon_flat <= mon_flat + 16'd1;
                    end
                end else begin
                    mon_flat <= 16'd0;
                end
            end
        end
    end

    task check_eq;
        input [511:0] label;
        input integer actual;
        input integer expected;
        inout integer total_cnt;
        inout integer err_cnt;
        begin
            total_cnt = total_cnt + 1;
            if (actual !== expected) begin
                $display("[FAIL] %0s : actual=%0d, expected=%0d @ %0t ps", label, actual, expected, $time);
                err_cnt = err_cnt + 1;
            end else begin
                $display("[PASS] %0s : %0d @ %0t ps", label, actual, $time);
            end
        end
    endtask

    task measure_pwm;
        output integer high_clk;
        output integer period_clk;
        output integer ja_mismatch;
        reg     prev;
        integer guard;
        begin
            high_clk    = 0;
            period_clk  = 0;
            ja_mismatch = 0;
            guard       = 0;
            prev = pwm_out;
            while (!(prev == 1'b0 && pwm_out == 1'b1) && guard < 25000) begin
                prev = pwm_out;
                @(posedge sys_clk); #1;
                guard = guard + 1;
            end
            begin : m_loop
                while (period_clk < 25000) begin
                    if (pwm_out) high_clk = high_clk + 1;
                    if (pwm_ja !== pwm_out) ja_mismatch = ja_mismatch + 1;
                    period_clk = period_clk + 1;
                    prev = pwm_out;
                    @(posedge sys_clk); #1;
                    if (prev == 1'b0 && pwm_out == 1'b1) disable m_loop;
                end
            end
        end
    endtask

    initial begin : main_test
        integer total_cnt, err_cnt;
        integer h_clk, p_clk, ja_err;
        integer hsync_low, hsync_per, vsync_low;
        integer blank_err, wave_green_px, hold_orange_px, off_red_px, osd_px, live_dot_px;
        integer high_row_px, low_row_px, pulse_cnt, prev_hi;
        integer ones_cnt;
        integer ln, px;
        time    t_demo_30_60, t_freq_25k, t_vga_start, t_hold_start;

        total_cnt = 0;
        err_cnt   = 0;

        $display("================================================================");
        $display("  MO PHONG HE THONG PWM + VGA (DONG BO TEN TIN HIEU pwm_gen.v)");
        $display("================================================================");

        $display("\n--- [1] Kiem tra Reset ---");
        pll_locked = 1'b0;
        sys_rst_n  = 1'b0;
        sw         = 4'b0001;
        btn        = 4'b0000;
        repeat (10) @(posedge clk_vga); #1;
        check_eq("Reset: pwm_out == 0",   pwm_out,   0, total_cnt, err_cnt);
        check_eq("Reset: pwm_ja  == 0",   pwm_ja,    0, total_cnt, err_cnt);
        check_eq("Reset: vga_r   == 0",   vga_r,     0, total_cnt, err_cnt);
        check_eq("Reset: vga_g   == 0",   vga_g,     0, total_cnt, err_cnt);
        check_eq("Reset: vga_b   == 0",   vga_b,     0, total_cnt, err_cnt);
        check_eq("Reset: vga_hsync == 1", vga_hsync, 1, total_cnt, err_cnt);
        check_eq("Reset: vga_vsync == 1", vga_vsync, 1, total_cnt, err_cnt);

        sys_rst_n  = 1'b1;
        pll_locked = 1'b1;

        $display("\n--- [2] Kiem tra loc chong doi nhieu ngan (< 10 ms) ---");
        #16500000;
        btn = 4'b1100; #2000000;
        btn = 4'b0000; #2000000;
        btn = 4'b1100; #3000000;
        btn = 4'b0000; #6000000;
        check_eq("Bounce rejected: led_status stays 3'b111", led_status, 3'b111, total_cnt, err_cnt);

        $display("\n--- [3A] 100 kHz (prescale_max = 9): 10%%, 50%%, 90%% ---");
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("100kHz (10%): led_status == 3'b111", led_status,    3'b111, total_cnt, err_cnt);
        check_eq("100kHz (10%): period_clk == 1000",   p_clk,         1000,   total_cnt, err_cnt);
        check_eq("100kHz (10%): high_clk == 100",      h_clk,         100,    total_cnt, err_cnt);
        check_eq("100kHz (10%): meas_duty_pct == 10",  meas_duty_pct, 10,     total_cnt, err_cnt);
        check_eq("100kHz (10%): meas_freq_khz == 100", meas_freq_khz, 100,    total_cnt, err_cnt);
        check_eq("100kHz (10%): pwm_ja == pwm_out",    ja_err,        0,      total_cnt, err_cnt);

        sw = 4'b1001; #16500000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("100kHz (50%): high_clk == 500",      h_clk,         500,    total_cnt, err_cnt);
        check_eq("100kHz (50%): meas_duty_pct == 50",  meas_duty_pct, 50,     total_cnt, err_cnt);

        sw = 4'b1110; #16500000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("100kHz (90%): high_clk == 900",      h_clk,         900,    total_cnt, err_cnt);
        check_eq("100kHz (90%): meas_duty_pct == 90",  meas_duty_pct, 90,     total_cnt, err_cnt);

        $display("\n--- [3B] 10 kHz (prescale_max = 99): 30%% -> 60%% (Shadow) -> 80%% ---");
        sw  = 4'b0100;
        btn = 4'b0110; #16500000; btn = 4'b0000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("10kHz (30%): led_status == 3'b100",  led_status,    3'b100, total_cnt, err_cnt);
        check_eq("10kHz (30%): period_clk == 10000",   p_clk,         10000,  total_cnt, err_cnt);
        check_eq("10kHz (30%): high_clk == 3000",      h_clk,         3000,   total_cnt, err_cnt);
        check_eq("10kHz (30%): duty_shadow == 30",     duty_shadow,   30,     total_cnt, err_cnt);
        check_eq("10kHz (30%): meas_duty_pct == 30",   meas_duty_pct, 30,     total_cnt, err_cnt);

        sw = 4'b1010;
        wait (duty_shadow == 7'd60);
        t_demo_30_60 = $time;
        $display("[MARKER 1] 10 kHz chuyen duty_in/duty_shadow 30%% -> 60%% tai T = %0t ps", t_demo_30_60);
        #500000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("10kHz (60%): prescale_max == 99",    prescale_max,  99,     total_cnt, err_cnt);
        check_eq("10kHz (60%): high_clk == 6000",      h_clk,         6000,   total_cnt, err_cnt);
        check_eq("10kHz (60%): meas_duty_pct == 60",   meas_duty_pct, 60,     total_cnt, err_cnt);
        check_eq("10kHz (60%): meas_freq_khz == 10",   meas_freq_khz, 10,     total_cnt, err_cnt);

        sw = 4'b1101; #16500000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("10kHz (80%): high_clk == 8000",      h_clk,         8000,   total_cnt, err_cnt);
        check_eq("10kHz (80%): meas_duty_pct == 80",   meas_duty_pct, 80,     total_cnt, err_cnt);

        $display("\n--- [3C] 25 kHz (prescale_max = 39): 20%%, 40%%, 70%% ---");
        sw  = 4'b0010;
        btn = 4'b0110;
        wait (prescale_max == 7'd39);
        t_freq_25k = $time;
        $display("[MARKER 2] Doi tan so 10 kHz -> 25 kHz (prescale_max 99 -> 39) tai T = %0t ps", t_freq_25k);
        #500000; btn = 4'b0000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("25kHz (20%): led_status == 3'b101",  led_status,    3'b101, total_cnt, err_cnt);
        check_eq("25kHz (20%): period_clk == 4000",    p_clk,         4000,   total_cnt, err_cnt);
        check_eq("25kHz (20%): high_clk == 800",       h_clk,         800,    total_cnt, err_cnt);
        check_eq("25kHz (20%): meas_duty_pct == 20",   meas_duty_pct, 20,     total_cnt, err_cnt);
        check_eq("25kHz (20%): meas_freq_khz == 25",   meas_freq_khz, 25,     total_cnt, err_cnt);

        sw = 4'b1000; #16500000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("25kHz (40%): high_clk == 1600",      h_clk,         1600,   total_cnt, err_cnt);
        check_eq("25kHz (40%): meas_duty_pct == 40",   meas_duty_pct, 40,     total_cnt, err_cnt);

        sw = 4'b1100; #16500000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("25kHz (70%): high_clk == 2800",      h_clk,         2800,   total_cnt, err_cnt);
        check_eq("25kHz (70%): meas_duty_pct == 70",   meas_duty_pct, 70,     total_cnt, err_cnt);

        $display("\n--- [3D] 50 kHz (prescale_max = 19): 60%% (chuan bi VGA & HOLD) ---");
        sw  = 4'b1010;
        btn = 4'b0110; #16500000; btn = 4'b0000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("50kHz (60%): led_status == 3'b110",  led_status,    3'b110, total_cnt, err_cnt);
        check_eq("50kHz (60%): period_clk == 2000",    p_clk,         2000,   total_cnt, err_cnt);
        check_eq("50kHz (60%): high_clk == 1200",      h_clk,         1200,   total_cnt, err_cnt);
        check_eq("50kHz (60%): meas_duty_pct == 60",   meas_duty_pct, 60,     total_cnt, err_cnt);
        check_eq("50kHz (60%): meas_freq_khz == 50",   meas_freq_khz, 50,     total_cnt, err_cnt);

        $display("\n--- [4] Kiem tra VGA Sync, Blanking, Song xanh, Cham RUN & OSD ---");
        t_vga_start = $time;
        $display("[MARKER 3] Quet khung VGA 640x480 @ 60 Hz bat dau tai T = %0t ps", t_vga_start);
        @(negedge vga_vsync);
        @(posedge vga_vsync);
        @(negedge vga_vsync);
        vsync_low = 0;
        while (vga_vsync == 1'b0) begin
            @(posedge clk_vga); #1;
            vsync_low = vsync_low + 1;
        end
        check_eq("VGA VSYNC low pulse (1600 clk = 2 lines)", vsync_low, 1600, total_cnt, err_cnt);

        @(negedge vga_hsync);
        hsync_low = 0;
        hsync_per = 0;
        while (vga_hsync == 1'b0) begin
            @(posedge clk_vga); #1;
            hsync_low = hsync_low + 1;
            hsync_per = hsync_per + 1;
        end
        while (vga_hsync == 1'b1) begin
            @(posedge clk_vga); #1;
            hsync_per = hsync_per + 1;
        end
        check_eq("VGA HSYNC low pulse (96 px)", hsync_low, 96,  total_cnt, err_cnt);
        check_eq("VGA HSYNC period (800 px)",   hsync_per, 800, total_cnt, err_cnt);

        @(negedge vga_vsync);
        @(posedge vga_vsync);
        repeat (33) @(negedge vga_hsync);

        blank_err     = 0;
        wave_green_px = 0;
        osd_px        = 0;
        high_row_px   = 0;
        live_dot_px   = 0;
        for (ln = 0; ln < 480; ln = ln + 1) begin
            for (px = 0; px < 143; px = px + 1) begin
                @(posedge clk_vga); #1;
                if ((vga_r | vga_g | vga_b) !== 4'h0) blank_err = blank_err + 1;
            end
            for (px = 0; px < 640; px = px + 1) begin
                @(posedge clk_vga); #1;
                if (vga_r == 4'h1 && vga_g == 4'hF && vga_b == 4'h3) begin
                    wave_green_px = wave_green_px + 1;
                    if (ln == 132) high_row_px = high_row_px + 1;
                end
                if ((ln >= 29 && ln < 45) && (px >= 20 && px < 164) && (vga_r >= 4'h8))
                    osd_px = osd_px + 1;
                if ((ln >= 34 && ln <= 39) && (px >= 502 && px <= 507) &&
                    (vga_r == 4'h2 && vga_g == 4'hF && vga_b == 4'h4))
                    live_dot_px = live_dot_px + 1;
            end
            for (px = 0; px < 17; px = px + 1) begin
                @(posedge clk_vga); #1;
                if ((vga_r | vga_g | vga_b) !== 4'h0) blank_err = blank_err + 1;
            end
        end
        check_eq("VGA full H-blanking RGB == 0 (160 px/line)", blank_err, 0, total_cnt, err_cnt);
        check_eq("VGA green wave rendered (>3000 px)",         (wave_green_px > 3000), 1, total_cnt, err_cnt);
        check_eq("VGA 60% wave high width (~360 px on y=132)", (high_row_px >= 340 && high_row_px <= 380), 1, total_cnt, err_cnt);
        check_eq("VGA OSD top text rendered (>400 px)",        (osd_px > 400), 1, total_cnt, err_cnt);
        check_eq("VGA RUN live dot rendered (32 px)",          live_dot_px, 32, total_cnt, err_cnt);

        $display("\n--- [5] Kiem tra HOLD (50 kHz: dong bang 60%% khi SW=20%%) & khoa BTN1 ---");
        t_hold_start = $time;
        $display("[MARKER 4] Vao che do HOLD (BTN0) & doi SW=20%% tai T = %0t ps", t_hold_start);
        btn = 4'b0001;
        sw  = 4'b0010;
        #16500000;
        btn = 4'b0000;
        measure_pwm(h_clk, p_clk, ja_err);
        measure_pwm(h_clk, p_clk, ja_err);
        check_eq("50kHz HOLD: real PWM switched to 20% (400 clk)", h_clk,         400, total_cnt, err_cnt);
        check_eq("50kHz HOLD: meas_duty_pct == 20",                meas_duty_pct, 20,  total_cnt, err_cnt);

        #16500000;
        btn = 4'b0010; #16500000; btn = 4'b0000;

        @(negedge vga_vsync);
        @(posedge vga_vsync);
        repeat (33) @(negedge vga_hsync);
        hold_orange_px = 0;
        high_row_px    = 0;
        live_dot_px    = 0;
        for (ln = 0; ln < 150; ln = ln + 1) begin
            repeat (143) @(posedge clk_vga);
            for (px = 0; px < 640; px = px + 1) begin
                @(posedge clk_vga); #1;
                if (ln == 25 && vga_r == 4'hE && vga_g == 4'h9 && vga_b == 4'h1)
                    hold_orange_px = hold_orange_px + 1;
                if (ln == 132 && vga_r == 4'hF && vga_g == 4'hA && vga_b == 4'h2)
                    high_row_px = high_row_px + 1;
                if ((ln >= 34 && ln <= 39) && (px >= 502 && px <= 507) &&
                    (vga_r == 4'h2 && vga_g == 4'hF && vga_b == 4'h4))
                    live_dot_px = live_dot_px + 1;
            end
            @(negedge vga_hsync);
        end
        check_eq("HOLD orange badge visible (>20 px)",            (hold_orange_px > 20), 1, total_cnt, err_cnt);
        check_eq("HOLD live dot turned OFF (0 px)",               live_dot_px, 0, total_cnt, err_cnt);
        check_eq("HOLD amber wave stays frozen at 60% (~360 px)", (high_row_px >= 340 && high_row_px <= 380), 1, total_cnt, err_cnt);

        #16500000;
        btn = 4'b0001; #16500000; btn = 4'b0000;
        @(negedge vga_vsync);
        @(posedge vga_vsync);
        @(negedge vga_vsync);
        @(posedge vga_vsync);
        repeat (33) @(negedge vga_hsync);
        pulse_cnt = 0;
        prev_hi   = 0;
        for (ln = 0; ln <= 132; ln = ln + 1) begin
            repeat (143) @(posedge clk_vga);
            for (px = 0; px < 640; px = px + 1) begin
                @(posedge clk_vga); #1;
                if (ln == 132 && px >= 20 && px < 620) begin
                    if (vga_r == 4'h1 && vga_g == 4'hF && vga_b == 4'h3) begin
                        if (!prev_hi) pulse_cnt = pulse_cnt + 1;
                        prev_hi = 1;
                    end else begin
                        prev_hi = 0;
                    end
                end
            end
            if (ln < 132) @(negedge vga_hsync);
        end
        check_eq("BTN1 locked in HOLD: still 3 pulses @ 5us/div", pulse_cnt, 3, total_cnt, err_cnt);

        $display("\n--- [6] Kiem tra 50 kHz cuc tri Duty 100%%, 0%% va che do PWM OFF ---");
        sw = 4'b1111;
        #16500000;
        ones_cnt = 0;
        repeat (2000) begin @(posedge sys_clk); #1; if (pwm_out) ones_cnt = ones_cnt + 1; end
        check_eq("50kHz (100%): pwm_out strictly 1 (2000/2000)", ones_cnt,      2000, total_cnt, err_cnt);
        check_eq("50kHz (100%): meas_duty_pct == 100",           meas_duty_pct, 100,  total_cnt, err_cnt);

        @(negedge vga_vsync);
        @(posedge vga_vsync);
        @(negedge vga_vsync);
        @(posedge vga_vsync);
        repeat (33) @(negedge vga_hsync);
        high_row_px = 0;
        for (ln = 0; ln <= 132; ln = ln + 1) begin
            repeat (143) @(posedge clk_vga);
            for (px = 0; px < 640; px = px + 1) begin
                @(posedge clk_vga); #1;
                if (ln == 132 && vga_r == 4'h1 && vga_g == 4'hF && vga_b == 4'h3)
                    high_row_px = high_row_px + 1;
            end
            if (ln < 132) @(negedge vga_hsync);
        end
        check_eq("50kHz (100%) Auto-Trigger flat HIGH (>550 px)", (high_row_px > 550), 1, total_cnt, err_cnt);

        sw = 4'b0000;
        #16500000;
        ones_cnt = 0;
        repeat (2000) begin @(posedge sys_clk); #1; if (pwm_out) ones_cnt = ones_cnt + 1; end
        check_eq("50kHz (0%): pwm_out strictly 0", ones_cnt,      0, total_cnt, err_cnt);
        check_eq("50kHz (0%): meas_duty_pct == 0", meas_duty_pct, 0, total_cnt, err_cnt);

        sw  = 4'b1111;
        btn = 4'b1000;
        #16500000;
        btn = 4'b0000;
        $display("[MARKER 5] Che do PWM OFF (BTN3, SW=100%%) tai T = %0t ps", $time);
        check_eq("PWM OFF: led_status == 3'b010", led_status, 3'b010, total_cnt, err_cnt);
        ones_cnt = 0;
        repeat (2000) begin @(posedge sys_clk); #1; if (pwm_out) ones_cnt = ones_cnt + 1; end
        check_eq("PWM OFF: pwm_out strictly 0",   ones_cnt,      0, total_cnt, err_cnt);
        check_eq("PWM OFF: meas_duty_pct == 0",   meas_duty_pct, 0, total_cnt, err_cnt);

        @(negedge vga_vsync);
        @(posedge vga_vsync);
        @(negedge vga_vsync);
        @(posedge vga_vsync);
        repeat (33) @(negedge vga_hsync);
        off_red_px = 0;
        low_row_px = 0;
        for (ln = 0; ln < 390; ln = ln + 1) begin
            repeat (143) @(posedge clk_vga);
            for (px = 0; px < 640; px = px + 1) begin
                @(posedge clk_vga); #1;
                if (ln == 25 && vga_r == 4'hE && vga_g == 4'h3 && vga_b == 4'h3)
                    off_red_px = off_red_px + 1;
                if (ln == 372 && vga_r == 4'h1 && vga_g == 4'hF && vga_b == 4'h3)
                    low_row_px = low_row_px + 1;
            end
            @(negedge vga_hsync);
        end
        check_eq("PWM OFF red badge visible (>20 px)",           (off_red_px > 20), 1, total_cnt, err_cnt);
        check_eq("PWM OFF Auto-Trigger flat LOW wave (>550 px)", (low_row_px > 550), 1, total_cnt, err_cnt);

        $display("\n================================================================");
        if (err_cnt == 0)
            $display("  KET QUA TONG: ALL %0d / %0d CHECKS PASSED (0 errors)", total_cnt, total_cnt);
        else
            $display("  KET QUA TONG: FAILED (%0d / %0d errors)", err_cnt, total_cnt);
        $display("================================================================");
        $finish;
    end

endmodule
