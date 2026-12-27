# Thiết kế máy phát xung PWM và hiển thị dạng sóng trên màn hình VGA trên kit FPGA Digilent Arty A7-35T

- **Sinh viên thực hiện:** Lê Văn Dương - MSSV: `DT070211`
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Công cụ & Phần cứng:** Xilinx Vivado 2022.2, Digilent Arty A7-35T (`XC7A35TICSG324-1L`), Digilent Pmod VGA (`RGB444`), Máy hiện sóng số Rigol DS1102E
- **Báo cáo PDF:** [BaoCao_TTCS2_LeVanDuong_DT070211.pdf](report/BaoCao_TTCS2_LeVanDuong_DT070211.pdf)
- **Video demo hoạt động thực tế:** [Xem trên YouTube](https://www.youtube.com/shorts/dp3Hs1GHKlg) | [Tệp MP4](video/Demo_PWM_VGA_ArtyA7_LeVanDuong_DT070211.mp4)

## 1. Tổng quan thiết kế

Hệ thống được mô tả hoàn toàn bằng Verilog HDL trên hai miền xung nhịp bất đồng bộ (`sys_clk = 100 MHz` và `clk_vga = 25,173 MHz` từ IP Clocking Wizard `MMCME2_ADV`), tích hợp:

- **Khối phát xung PWM (`pwm_gen.v`):** Bộ chia tiền tần `0..N_pre` (`prescale_max ∈ {99, 39, 19, 9}`) kết hợp bộ đếm răng cưa 100 bước (`pwm_cnt: 0..99`) và cặp thanh ghi đệm bóng (`freq_shadow`, `duty_shadow`) chỉ chốt tại cuối chu kỳ (`pwm_cnt == 99`) giúp chuyển đổi tần số (`10 / 25 / 50 / 100 kHz`) và hệ số lấp đầy (`0% – 100%`, bước `10%`) không rách xung.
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
├── sim/                     # Testbench mô phỏng hành vi (tb_pwm_vga_system.v)
├── bitstream/               # Tệp design_1_wrapper.bit nạp trực tiếp xuống Arty A7-35T
├── report/                  # Báo cáo Thực tập cơ sở 2 (BaoCao_TTCS2_LeVanDuong_DT070211.pdf)
├── video/                   # Video demo hoạt động thực tế (Demo_PWM_VGA_ArtyA7_LeVanDuong_DT070211.mp4)
└── images/
    ├── simulation/          # Ảnh dạng sóng mô phỏng Vivado XSim
    ├── vivado/              # Ảnh Block Design, Utilization, Device, Timing, Power
    └── test/                # Ảnh kết nối Pmod VGA & 7 trường hợp kiểm thử thực tế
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

## 4. Kết quả mô phỏng & kiểm thử thực tế

### 4.1. Mô phỏng hành vi (Vivado XSim)

Testbench `sim/tb_pwm_vga_system.v` mô phỏng tổng quát các kịch bản hoạt động chính của hệ thống trước khi nạp phần cứng:
- Kiểm chứng khả năng phát xung PWM ở đủ 4 mức tần số (`10 kHz`, `25 kHz`, `50 kHz`, `100 kHz`) cùng các mức Duty Cycle từ `0%` đến `100%`.
- Kiểm chứng cơ chế thanh ghi đệm bóng (`freq_shadow`, `duty_shadow`) chỉ cập nhật giá trị mới đúng cuối chu kỳ (`pwm_cnt == 99`), giúp thay đổi Duty Cycle hoặc chuyển tần số giữa chu kỳ mà không gây rách xung.
- Kiểm chứng chế độ tắt ngõ ra an toàn (`PWM OFF` qua `BTN3`), chế độ đóng băng hiển thị (`HOLD` qua `BTN0`) và hoạt động của cụm đồng bộ tạo ảnh VGA `640×480 @ 60 Hz`.

#### Chuyển đổi Duty Cycle (`30% → 60%`) tại `10 kHz` với cơ chế chốt đệm bóng
![Mô phỏng đổi Duty 30% sang 60%](images/simulation/sim_pwm_duty_step.png)

#### Chuyển đổi tần số (`10 kHz → 25 kHz`) và cập nhật đồng bộ `prescale_max`, `duty_shadow`
![Mô phỏng đổi tần số 10 kHz sang 25 kHz](images/simulation/sim_pwm_freq_switch.png)

#### Chế độ tắt ngõ ra an toàn `PWM OFF` bằng `BTN3`
![Mô phỏng chế độ PWM OFF](images/simulation/sim_pwm_off_safety.png)

#### Tín hiệu đồng bộ `vga_hsync`, `vga_vsync` và dữ liệu màu `RGB444`
![Mô phỏng tín hiệu VGA](images/simulation/sim_vga_hsync_rgb.png)

---

### 4.2. Kiểm thử thực tế trên phần cứng

#### Video demo hoạt động thực tế
Xem trực tiếp video kiểm thử 4 chế độ (Duty Cycle `SW0–SW3`, chuyển tần số `BTN2` & `Time/div` `BTN1`, đóng băng `HOLD` `BTN0`, bật/tắt `PWM ON/OFF` `BTN3`) trên YouTube:
- Liên kết YouTube: **[Máy phát xung PWM hiển thị trên VGA và kit Arty A7-35T](https://www.youtube.com/shorts/dp3Hs1GHKlg)**
- Tệp MP4 trực tiếp trong kho: **[Demo_PWM_VGA_ArtyA7_LeVanDuong_DT070211.mp4](video/Demo_PWM_VGA_ArtyA7_LeVanDuong_DT070211.mp4)**

#### Kết nối Digilent Pmod VGA với kit FPGA Digilent Arty A7-35T
Mô-đun Digilent Pmod VGA được cắm vào hai cổng `JB` và `JC` trên bo Arty A7-35T để xuất tín hiệu hình ảnh `RGB444` + `HSYNC/VSYNC` ra màn hình VGA; tín hiệu xung PWM thực tế được lấy tại chân `JA[0]` (`G13`) để đo kiểm đối chiếu bằng máy hiện sóng số Rigol DS1102E.

![Kết nối Pmod VGA với kit Digilent Arty A7-35T](images/test/pmod_vga_connection.jpg)

---

#### Trường hợp 1: Tần số `100 kHz`, Duty `50%`, thang `2,5 us/div`

| Màn hình VGA | Máy hiện sóng Rigol DS1102E | Trạng thái kit Arty A7-35T |
| :---: | :---: | :---: |
| ![TH1 VGA](images/test/case1_vga.jpg) | ![TH1 Rigol](images/test/case1_rigol.jpg) | ![TH1 Kit](images/test/case1_kit.jpg) |

#### Trường hợp 2: Tần số `10 kHz`, Duty `30%`, thang `25,0 us/div`

| Màn hình VGA | Máy hiện sóng Rigol DS1102E | Trạng thái kit Arty A7-35T |
| :---: | :---: | :---: |
| ![TH2 VGA](images/test/case2_vga.jpg) | ![TH2 Rigol](images/test/case2_rigol.jpg) | ![TH2 Kit](images/test/case2_kit.jpg) |

#### Trường hợp 3: Tần số `25 kHz`, Duty `80%`, thang `10,0 us/div`

| Màn hình VGA | Máy hiện sóng Rigol DS1102E | Trạng thái kit Arty A7-35T |
| :---: | :---: | :---: |
| ![TH3 VGA](images/test/case3_vga.jpg) | ![TH3 Rigol](images/test/case3_rigol.jpg) | ![TH3 Kit](images/test/case3_kit.jpg) |

#### Trường hợp 4: Tần số `50 kHz`, Duty `60%`, thang `5,0 us/div`

| Màn hình VGA | Máy hiện sóng Rigol DS1102E | Trạng thái kit Arty A7-35T |
| :---: | :---: | :---: |
| ![TH4 VGA](images/test/case4_vga.jpg) | ![TH4 Rigol](images/test/case4_rigol.jpg) | ![TH4 Kit](images/test/case4_kit.jpg) |

#### Trường hợp 5: Chế độ đóng băng `HOLD` và khóa nút `BTN1`

| Màn hình VGA | Máy hiện sóng Rigol DS1102E | Trạng thái kit Arty A7-35T |
| :---: | :---: | :---: |
| ![TH5 VGA](images/test/case5_vga.jpg) | ![TH5 Rigol](images/test/case5_rigol.jpg) | ![TH5 Kit](images/test/case5_kit.jpg) |

#### Trường hợp 6: Cực trị Duty `100%` và đối chiếu cực trị Duty `0%`

| Màn hình VGA (`100%`) | Máy hiện sóng Rigol DS1102E (`100%`) | Trạng thái kit (`100%`) |
| :---: | :---: | :---: |
| ![TH6 VGA 100%](images/test/case6_vga.jpg) | ![TH6 Rigol 100%](images/test/case6_rigol.jpg) | ![TH6 Kit 100%](images/test/case6_kit.jpg) |

| Màn hình VGA (`0%`) |
| :---: |
| ![TH6 bổ sung VGA 0%](images/test/case0_zero_vga.jpg) |

#### Trường hợp 7: Tắt ngõ ra an toàn `PWM OFF` bằng nút `BTN3`

| Màn hình VGA | Máy hiện sóng Rigol DS1102E | Trạng thái kit Arty A7-35T |
| :---: | :---: | :---: |
| ![TH7 VGA](images/test/case7_vga.jpg) | ![TH7 Rigol](images/test/case7_rigol.jpg) | ![TH7 Kit](images/test/case7_kit.jpg) |