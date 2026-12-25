set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports { sys_clk_0 }];
create_clock -add -name sys_clk_pin -period 10.000 -waveform {0.000 5.000} [get_ports { sys_clk_0 }];
set_property -dict { PACKAGE_PIN C2  IOSTANDARD LVCMOS33 } [get_ports { sys_rst_n_0 }];

set_property -dict { PACKAGE_PIN H5  IOSTANDARD LVCMOS33 } [get_ports { pwm_out_0 }];
set_property -dict { PACKAGE_PIN G13 IOSTANDARD LVCMOS33 } [get_ports { pwm_ja_0 }];

set_property -dict { PACKAGE_PIN J5  IOSTANDARD LVCMOS33 } [get_ports { led_status_0[0] }];
set_property -dict { PACKAGE_PIN T9  IOSTANDARD LVCMOS33 } [get_ports { led_status_0[1] }];
set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports { led_status_0[2] }];

set_property -dict { PACKAGE_PIN A8  IOSTANDARD LVCMOS33 } [get_ports { sw_0[0] }];
set_property -dict { PACKAGE_PIN C11 IOSTANDARD LVCMOS33 } [get_ports { sw_0[1] }];
set_property -dict { PACKAGE_PIN C10 IOSTANDARD LVCMOS33 } [get_ports { sw_0[2] }];
set_property -dict { PACKAGE_PIN A10 IOSTANDARD LVCMOS33 } [get_ports { sw_0[3] }];

set_property -dict { PACKAGE_PIN D9  IOSTANDARD LVCMOS33 } [get_ports { btn_0[0] }];
set_property -dict { PACKAGE_PIN C9  IOSTANDARD LVCMOS33 } [get_ports { btn_0[1] }];
set_property -dict { PACKAGE_PIN B9  IOSTANDARD LVCMOS33 } [get_ports { btn_0[2] }];
set_property -dict { PACKAGE_PIN B8  IOSTANDARD LVCMOS33 } [get_ports { btn_0[3] }];

set_property -dict { PACKAGE_PIN E15 IOSTANDARD LVCMOS33 } [get_ports { vga_r_0[0] }];
set_property -dict { PACKAGE_PIN E16 IOSTANDARD LVCMOS33 } [get_ports { vga_r_0[1] }];
set_property -dict { PACKAGE_PIN D15 IOSTANDARD LVCMOS33 } [get_ports { vga_r_0[2] }];
set_property -dict { PACKAGE_PIN C15 IOSTANDARD LVCMOS33 } [get_ports { vga_r_0[3] }];

set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports { vga_b_0[0] }];
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports { vga_b_0[1] }];
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports { vga_b_0[2] }];
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports { vga_b_0[3] }];

set_property -dict { PACKAGE_PIN U12 IOSTANDARD LVCMOS33 } [get_ports { vga_g_0[0] }];
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports { vga_g_0[1] }];
set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports { vga_g_0[2] }];
set_property -dict { PACKAGE_PIN V11 IOSTANDARD LVCMOS33 } [get_ports { vga_g_0[3] }];

set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports { vga_hsync_0 }];
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports { vga_vsync_0 }];
set_property IOB TRUE [get_ports { vga_r_0[*] vga_g_0[*] vga_b_0[*] vga_hsync_0 vga_vsync_0 }];

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

set_max_delay -datapath_only \
    -from [get_cells -hierarchical -filter {NAME =~ *req_tog_reg}] \
    -to   [get_cells -hierarchical -filter {NAME =~ *req_s0_reg}] 8.000
set_max_delay -datapath_only \
    -from [get_cells -hierarchical -filter {NAME =~ *ack_vga_reg}] \
    -to   [get_cells -hierarchical -filter {NAME =~ *ack_s0_reg}] 8.000
set_max_delay -datapath_only \
    -from [get_cells -hierarchical -filter {NAME =~ *cdc_hold_reg*}] \
    -to   [get_cells -hierarchical -filter {NAME =~ *status_vga_reg*}] 8.000
set_bus_skew \
    -from [get_cells -hierarchical -filter {NAME =~ *cdc_hold_reg*}] \
    -to   [get_cells -hierarchical -filter {NAME =~ *status_vga_reg*}] 5.000

set_max_delay -datapath_only \
    -from [get_cells -hierarchical -filter {NAME =~ *vblank_trig_reg}] \
    -to   [get_cells -hierarchical -filter {NAME =~ *vb_s0_reg}] 8.000
set_max_delay -datapath_only \
    -from [get_cells -hierarchical -filter {NAME =~ *pub_bank_reg}] \
    -to   [get_cells -hierarchical -filter {NAME =~ *bank_s0_reg}] 8.000

set_false_path -to   [get_pins -hierarchical *rst_sync_*/PRE]
set_false_path -from [get_ports {sw_0[*] btn_0[*] sys_rst_n_0}]
set_false_path -to   [get_ports {pwm_out_0 pwm_ja_0 led_status_0[*] vga_*}]
