# Thiết kế máy phát xung PWM và hiển thị dạng sóng trên màn hình VGA trên kit FPGA Digilent Arty A7-35T

- **Sinh viên thực hiện:** Lê Văn Dương — MSSV: `DT070211`
- **Đơn vị:** Khoa Điện tử – Vi mạch, Học viện Kỹ thuật Mật mã
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Công cụ & Phần cứng:** Xilinx Vivado 2022.2, Digilent Arty A7-35T (`XC7A35TICSG324-1L`), Digilent Pmod VGA (`RGB444`), Máy hiện sóng số Rigol DS1102E

## 1. Tổng quan thiết kế

Hệ thống được mô tả hoàn toàn bằng Verilog HDL trên hai miền xung nhịp bất đồng bộ (`sys_clk = 100 MHz` và `clk_vga = 25,173 MHz` từ IP Clocking Wizard `MMCME2_ADV`), tích hợp:

- **Khối phát xung PWM (`pwm_gen.v`):** Bộ chia tiền tần `0..N_pre` (`prescale_max ∈ {99, 39, 19, 9}`) kết hợp bộ đếm răng cưa 100 bước (`pwm_cnt: 0..99`) và cặp thanh ghi đệm bóng (`freq_shadow`, `duty_shadow`) chỉ chốt tại cuối chu kỳ (`pwm_cnt == 99`) giúp chuyển đổi tần số (`10 / 25 / 50 / 100 kHz`) và hệ số lấp đầy (`0% – 100%`, bước `10%`) không rách xung, 0 DSP48E1.
- **Khối điều khiển ngoại vi (`input_ctrl.v`):** Đồng bộ hóa 2-FF và lọc chống dội cho 4 công tắc `SW0–SW3` (trọng số `10%, 20%, 30%, 40%`) cùng 4 nút nhấn `BTN0–BTN3` (`RUN/HOLD`, `Time/div`, `Freq`, `PWM ON/OFF`).
- **Khối thu mẫu sóng thật (`wave_sampler.v`):** Kiến trúc Ping-Pong Simple Dual-Port BRAM trên 1 khối `RAMB18E1`, kích khởi cạnh lên (rising-edge trigger), tự kích sau `120 us` cho mức phẳng `0%` / `100%` / `OFF`, 4 thang thời gian `2,5 / 5,0 / 10,0 / 25,0 us/div`.
- **Khối hiển thị VGA & OSD (`vga_sync.v`, `vga_render.v`, `osd_font.v`):** Chuẩn VESA `640×480 @ 60 Hz`, lưới chia `12×6` ô, đồng bộ dữ liệu trạng thái liên miền xung nhịp bằng giao thức bắt tay toggle vòng kín 10 bit, 14 thanh ghi ngõ ra đóng gói `IOB TRUE`.

## 2. Cấu trúc thư mục

```text
fpga-pwm-vga-arty-a7-35t/
├── rtl/                     # Mã nguồn Verilog HDL & Block Design (design_1.bd)
│   ├── top_module.v
│   ├── input_ctrl.v
│   ├── pwm_gen.v
│   ├── wave_sampler.v
│   ├── vga_sync.v
│   ├── vga_render.v
│   ├── osd_font.v
│   └── design_1.bd
├── constraints/             # Ràng buộc chân vật lý, IOB và CDC (arty_a7_35t.xdc)
├── sim/                     # Testbench tự kiểm tra (67/67 PASS) & 4 tệp cấu hình sóng .wcfg
├── bitstream/               # Tệp design_1_wrapper.bit nạp trực tiếp xuống Arty A7-35T
├── reports/                 # Báo cáo Utilization, Timing, Power, CDC từ Vivado 2022.2
└── images/
    ├── simulation/          # Ảnh dạng sóng mô phỏng Vivado XSim (Hình 3.5 – 3.8)
    ├── vivado/              # Ảnh Block Design, Utilization, Device, Timing, Power
    └── hardware_test/       # Ảnh kiểm thử thực tế trên kit Arty A7-35T, màn VGA & Rigol DS1102E
```

## 3. Ánh xạ điều khiển trên kit Arty A7-35T

| Ngoại vi | Chức năng |
| :--- | :--- |
| `SW3..SW0` | Cài đặt hệ số lấp đầy Duty Cycle theo tổng trọng số `40% + 30% + 20% + 10%` (`0% – 100%`) |
| `BTN0` | Chuyển đổi chế độ `RUN` (sóng xanh lá, chấm nhịp chớp) / `HOLD` (đóng băng sóng màu cam) |
| `BTN1` | Chuyển đổi 4 thang thời gian ngang `Time/div`: `2,5 / 5,0 / 10,0 / 25,0 us/div` |
| `BTN2` | Chuyển đổi 4 tần số PWM: `10 / 25 / 50 / 100 kHz` |
| `BTN3` | Bật / tắt ngõ ra PWM an toàn (`PWM ON / OFF`) |
| `Pmod JA Pin 1 (G13)` | Chân xuất tín hiệu PWM `3,3 V` đo kiểm bằng máy hiện sóng |
| `LD4 (H5)` | Đèn LED phản ánh độ sáng theo Duty Cycle PWM |
| `LD7..LD5` | Hiển thị trạng thái `pwm_en` (`LD7`) và mã tần số `freq_sel[1:0]` (`LD6..LD5`) |

## 4. Kết quả mô phỏng & tổng hợp phần cứng (Vivado 2022.2)

- **Mô phỏng hành vi XSim (`tb_pwm_vga_system.v`):** **67 / 67 PASS (0 lỗi)** trong `479,57 ms` thời gian mô phỏng, kiểm chứng đủ 4 tần số, 11 mức Duty Cycle (`0% – 100%`), chốt đệm bóng không rách xung, `HOLD`, `PWM OFF`, và khung hình VGA `640×480 @ 60 Hz`.
- **Tài nguyên (`xc7a35ticsg324-1L`):** `586 LUT` (`2,82%`), `203 FF` (`0,49%`), `0,5 BRAM / 1 RAMB18E1` (`1,00%`), `0 DSP`, `0 Latch`, `14 OLOGIC`, `1 MMCM`, `4 BUFG`.
- **Định thời & Công suất:** `WNS = +4,863 ns`, `WHS = +0,122 ns`, `WPWS = +3,000 ns` (0 điểm vi phạm), công suất chip `0,188 W`.

### Một số hình ảnh kiểm chứng

#### Dạng sóng mô phỏng Vivado XSim (đổi Duty `30% → 60%` tại `10 kHz`)
![Mô phỏng đổi Duty 30% sang 60%](images/simulation/sim_pwm_duty_step.png)

#### Kiểm thử thực tế trên kit Arty A7-35T, màn hình VGA và Rigol DS1102E (`50 kHz`, `60%`)
![Màn hình VGA 50 kHz 60%](images/hardware_test/case5_vga.jpg)
![Máy hiện sóng Rigol DS1102E 50 kHz 60%](images/hardware_test/case5_rigol.jpg)
