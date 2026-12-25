`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: osd_font
// Description: Bo Font bitmap 6x7 nam gon trong o 8x8 (bit[7] la ben trai, row 0 la tren cung)
//              Ho tro day du chu so 0-9, chu hoa A-Z va ky tu dac biet cho OSD Oscilloscope.
//////////////////////////////////////////////////////////////////////////////////

module osd_font (
    input  wire [6:0] char_code, // Ma ASCII 7-bit
    input  wire [2:0] row,       // Dong 0..7 trong o 8x8
    output reg  [7:0] pixels     // 8 bit ngang: bit[7] = cot 0 (trai) .. bit[0] = cot 7 (phai)
);
    always @(*) begin
        pixels = 8'h00;
        case (char_code)
            // Ky tu trang & ky hieu
            7'd32: pixels = 8'h00; // ' '
            7'd37: begin // '%'
                case (row)
                    3'd0: pixels = 8'hC4; // ##...#..
                    3'd1: pixels = 8'hC8; // ##..#...
                    3'd2: pixels = 8'h10; // ...#....
                    3'd3: pixels = 8'h20; // ..#.....
                    3'd4: pixels = 8'h40; // .#......
                    3'd5: pixels = 8'h8C; // #...##..
                    3'd6: pixels = 8'h0C; // ....##..
                    default: pixels = 8'h00;
                endcase
            end
            7'd40: begin // '('
                case (row)
                    3'd0: pixels = 8'h18; // ...##...
                    3'd1: pixels = 8'h30; // ..##....
                    3'd2: pixels = 8'h60; // .##.....
                    3'd3: pixels = 8'h60; // .##.....
                    3'd4: pixels = 8'h60; // .##.....
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'h18; // ...##...
                    default: pixels = 8'h00;
                endcase
            end
            7'd41: begin // ')'
                case (row)
                    3'd0: pixels = 8'h60; // .##.....
                    3'd1: pixels = 8'h30; // ..##....
                    3'd2: pixels = 8'h18; // ...##...
                    3'd3: pixels = 8'h18; // ...##...
                    3'd4: pixels = 8'h18; // ...##...
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'h60; // .##.....
                    default: pixels = 8'h00;
                endcase
            end
            7'd45: begin // '-'
                case (row)
                    3'd3: pixels = 8'h7C; // .#####..
                    default: pixels = 8'h00;
                endcase
            end
            7'd46: begin // '.'
                case (row)
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'h30; // ..##....
                    default: pixels = 8'h00;
                endcase
            end
            7'd47: begin // '/'
                case (row)
                    3'd0: pixels = 8'h04; // .....#..
                    3'd1: pixels = 8'h08; // ....#...
                    3'd2: pixels = 8'h10; // ...#....
                    3'd3: pixels = 8'h20; // ..#.....
                    3'd4: pixels = 8'h40; // .#......
                    3'd5: pixels = 8'h80; // #.......
                    3'd6: pixels = 8'h80; // #.......
                    default: pixels = 8'h00;
                endcase
            end
            7'd58: begin // ':'
                case (row)
                    3'd1: pixels = 8'h30; // ..##....
                    3'd2: pixels = 8'h30; // ..##....
                    3'd4: pixels = 8'h30; // ..##....
                    3'd5: pixels = 8'h30; // ..##....
                    default: pixels = 8'h00;
                endcase
            end

            // Chu so '0'..'9' (ASCII 48..57)
            7'd48: begin // '0'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hDC; // ##.###..
                    3'd3: pixels = 8'hEC; // ###.##..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd49: begin // '1'
                case (row)
                    3'd0: pixels = 8'h30; // ..##....
                    3'd1: pixels = 8'h70; // .###....
                    3'd2: pixels = 8'h30; // ..##....
                    3'd3: pixels = 8'h30; // ..##....
                    3'd4: pixels = 8'h30; // ..##....
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'hFC; // ######..
                    default: pixels = 8'h00;
                endcase
            end
            7'd50: begin // '2'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'h0C; // ....##..
                    3'd3: pixels = 8'h38; // ..###...
                    3'd4: pixels = 8'h60; // .##.....
                    3'd5: pixels = 8'hC0; // ##......
                    3'd6: pixels = 8'hFC; // ######..
                    default: pixels = 8'h00;
                endcase
            end
            7'd51: begin // '3'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'h0C; // ....##..
                    3'd3: pixels = 8'h38; // ..###...
                    3'd4: pixels = 8'h0C; // ....##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd52: begin // '4'
                case (row)
                    3'd0: pixels = 8'h1C; // ...###..
                    3'd1: pixels = 8'h3C; // ..####..
                    3'd2: pixels = 8'h6C; // .##.##..
                    3'd3: pixels = 8'hCC; // ##..##..
                    3'd4: pixels = 8'hFE; // #######.
                    3'd5: pixels = 8'h0C; // ....##..
                    3'd6: pixels = 8'h0C; // ....##..
                    default: pixels = 8'h00;
                endcase
            end
            7'd53: begin // '5'
                case (row)
                    3'd0: pixels = 8'hFC; // ######..
                    3'd1: pixels = 8'hC0; // ##......
                    3'd2: pixels = 8'hF8; // #####...
                    3'd3: pixels = 8'h0C; // ....##..
                    3'd4: pixels = 8'h0C; // ....##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd54: begin // '6'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hC0; // ##......
                    3'd2: pixels = 8'hF8; // #####...
                    3'd3: pixels = 8'hCC; // ##..##..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd55: begin // '7'
                case (row)
                    3'd0: pixels = 8'hFC; // ######..
                    3'd1: pixels = 8'h0C; // ....##..
                    3'd2: pixels = 8'h18; // ...##...
                    3'd3: pixels = 8'h30; // ..##....
                    3'd4: pixels = 8'h30; // ..##....
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'h30; // ..##....
                    default: pixels = 8'h00;
                endcase
            end
            7'd56: begin // '8'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'h78; // .####...
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd57: begin // '9'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'h7C; // .#####..
                    3'd4: pixels = 8'h0C; // ....##..
                    3'd5: pixels = 8'h18; // ...##...
                    3'd6: pixels = 8'h70; // .###....
                    default: pixels = 8'h00;
                endcase
            end

            // Chu in hoa 'A'..'Z' (ASCII 65..90)
            7'd65: begin // 'A'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hFC; // ######..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'hCC; // ##..##..
                    default: pixels = 8'h00;
                endcase
            end
            7'd67: begin // 'C'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hC0; // ##......
                    3'd3: pixels = 8'hC0; // ##......
                    3'd4: pixels = 8'hC0; // ##......
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd68: begin // 'D'
                case (row)
                    3'd0: pixels = 8'hF8; // #####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hCC; // ##..##..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'hF8; // #####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd69: begin // 'E'
                case (row)
                    3'd0: pixels = 8'hFC; // ######..
                    3'd1: pixels = 8'hC0; // ##......
                    3'd2: pixels = 8'hC0; // ##......
                    3'd3: pixels = 8'hF8; // #####...
                    3'd4: pixels = 8'hC0; // ##......
                    3'd5: pixels = 8'hC0; // ##......
                    3'd6: pixels = 8'hFC; // ######..
                    default: pixels = 8'h00;
                endcase
            end
            7'd70: begin // 'F'
                case (row)
                    3'd0: pixels = 8'hFC; // ######..
                    3'd1: pixels = 8'hC0; // ##......
                    3'd2: pixels = 8'hC0; // ##......
                    3'd3: pixels = 8'hF8; // #####...
                    3'd4: pixels = 8'hC0; // ##......
                    3'd5: pixels = 8'hC0; // ##......
                    3'd6: pixels = 8'hC0; // ##......
                    default: pixels = 8'h00;
                endcase
            end
            7'd71: begin // 'G'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hC0; // ##......
                    3'd3: pixels = 8'hDC; // ##.###..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd72: begin // 'H'
                case (row)
                    3'd0: pixels = 8'hCC; // ##..##..
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hFC; // ######..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'hCC; // ##..##..
                    default: pixels = 8'h00;
                endcase
            end
            7'd73: begin // 'I'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'h30; // ..##....
                    3'd2: pixels = 8'h30; // ..##....
                    3'd3: pixels = 8'h30; // ..##....
                    3'd4: pixels = 8'h30; // ..##....
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd74: begin // 'J'
                case (row)
                    3'd0: pixels = 8'h3C; // ..####..
                    3'd1: pixels = 8'h18; // ...##...
                    3'd2: pixels = 8'h18; // ...##...
                    3'd3: pixels = 8'h18; // ...##...
                    3'd4: pixels = 8'hD8; // ##.##...
                    3'd5: pixels = 8'hD8; // ##.##...
                    3'd6: pixels = 8'h70; // .###....
                    default: pixels = 8'h00;
                endcase
            end
            7'd75: begin // 'K'
                case (row)
                    3'd0: pixels = 8'hCC; // ##..##..
                    3'd1: pixels = 8'hD8; // ##.##...
                    3'd2: pixels = 8'hF0; // ####....
                    3'd3: pixels = 8'hE0; // ###.....
                    3'd4: pixels = 8'hF0; // ####....
                    3'd5: pixels = 8'hD8; // ##.##...
                    3'd6: pixels = 8'hCC; // ##..##..
                    default: pixels = 8'h00;
                endcase
            end
            7'd76: begin // 'L'
                case (row)
                    3'd0: pixels = 8'hC0; // ##......
                    3'd1: pixels = 8'hC0; // ##......
                    3'd2: pixels = 8'hC0; // ##......
                    3'd3: pixels = 8'hC0; // ##......
                    3'd4: pixels = 8'hC0; // ##......
                    3'd5: pixels = 8'hC0; // ##......
                    3'd6: pixels = 8'hFC; // ######..
                    default: pixels = 8'h00;
                endcase
            end
            7'd77: begin // 'M'
                case (row)
                    3'd0: pixels = 8'hC6; // ##...##.
                    3'd1: pixels = 8'hEE; // ###.###.
                    3'd2: pixels = 8'hFE; // #######.
                    3'd3: pixels = 8'hD6; // ##.#.##.
                    3'd4: pixels = 8'hC6; // ##...##.
                    3'd5: pixels = 8'hC6; // ##...##.
                    3'd6: pixels = 8'hC6; // ##...##.
                    default: pixels = 8'h00;
                endcase
            end
            7'd78: begin // 'N'
                case (row)
                    3'd0: pixels = 8'hCC; // ##..##..
                    3'd1: pixels = 8'hEC; // ###.##..
                    3'd2: pixels = 8'hFC; // ######..
                    3'd3: pixels = 8'hFC; // ######..
                    3'd4: pixels = 8'hDC; // ##.###..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'hCC; // ##..##..
                    default: pixels = 8'h00;
                endcase
            end
            7'd79: begin // 'O'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hCC; // ##..##..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd80: begin // 'P'
                case (row)
                    3'd0: pixels = 8'hF8; // #####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hF8; // #####...
                    3'd4: pixels = 8'hC0; // ##......
                    3'd5: pixels = 8'hC0; // ##......
                    3'd6: pixels = 8'hC0; // ##......
                    default: pixels = 8'h00;
                endcase
            end
            7'd81: begin // 'Q'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hCC; // ##..##..
                    3'd4: pixels = 8'hDC; // ##.###..
                    3'd5: pixels = 8'h78; // .####...
                    3'd6: pixels = 8'h1C; // ...###..
                    default: pixels = 8'h00;
                endcase
            end
            7'd82: begin // 'R'
                case (row)
                    3'd0: pixels = 8'hF8; // #####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hF8; // #####...
                    3'd4: pixels = 8'hD8; // ##.##...
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'hCC; // ##..##..
                    default: pixels = 8'h00;
                endcase
            end
            7'd83: begin // 'S'
                case (row)
                    3'd0: pixels = 8'h78; // .####...
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hC0; // ##......
                    3'd3: pixels = 8'h78; // .####...
                    3'd4: pixels = 8'h0C; // ....##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd84: begin // 'T'
                case (row)
                    3'd0: pixels = 8'hFC; // ######..
                    3'd1: pixels = 8'h30; // ..##....
                    3'd2: pixels = 8'h30; // ..##....
                    3'd3: pixels = 8'h30; // ..##....
                    3'd4: pixels = 8'h30; // ..##....
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'h30; // ..##....
                    default: pixels = 8'h00;
                endcase
            end
            7'd85: begin // 'U'
                case (row)
                    3'd0: pixels = 8'hCC; // ##..##..
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hCC; // ##..##..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'hCC; // ##..##..
                    3'd6: pixels = 8'h78; // .####...
                    default: pixels = 8'h00;
                endcase
            end
            7'd86: begin // 'V'
                case (row)
                    3'd0: pixels = 8'hCC; // ##..##..
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'hCC; // ##..##..
                    3'd4: pixels = 8'hCC; // ##..##..
                    3'd5: pixels = 8'h78; // .####...
                    3'd6: pixels = 8'h30; // ..##....
                    default: pixels = 8'h00;
                endcase
            end
            7'd87: begin // 'W'
                case (row)
                    3'd0: pixels = 8'hC6; // ##...##.
                    3'd1: pixels = 8'hC6; // ##...##.
                    3'd2: pixels = 8'hC6; // ##...##.
                    3'd3: pixels = 8'hD6; // ##.#.##.
                    3'd4: pixels = 8'hFE; // #######.
                    3'd5: pixels = 8'hEE; // ###.###.
                    3'd6: pixels = 8'hC6; // ##...##.
                    default: pixels = 8'h00;
                endcase
            end
            7'd89: begin // 'Y'
                case (row)
                    3'd0: pixels = 8'hCC; // ##..##..
                    3'd1: pixels = 8'hCC; // ##..##..
                    3'd2: pixels = 8'hCC; // ##..##..
                    3'd3: pixels = 8'h78; // .####...
                    3'd4: pixels = 8'h30; // ..##....
                    3'd5: pixels = 8'h30; // ..##....
                    3'd6: pixels = 8'h30; // ..##....
                    default: pixels = 8'h00;
                endcase
            end
            7'd90: begin // 'Z'
                case (row)
                    3'd0: pixels = 8'hFC; // ######..
                    3'd1: pixels = 8'h0C; // ....##..
                    3'd2: pixels = 8'h18; // ...##...
                    3'd3: pixels = 8'h30; // ..##....
                    3'd4: pixels = 8'h60; // .##.....
                    3'd5: pixels = 8'hC0; // ##......
                    3'd6: pixels = 8'hFC; // ######..
                    default: pixels = 8'h00;
                endcase
            end
            default: pixels = 8'h00;
        endcase
    end
endmodule
