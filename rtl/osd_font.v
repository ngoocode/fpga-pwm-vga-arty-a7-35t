`timescale 1ns / 1ps

module osd_font (
    input  wire [6:0] char_code,
    input  wire [2:0] row,
    output reg  [7:0] pixels
);
    always @(*) begin
        pixels = 8'h00;
        case (char_code)

            7'd32: pixels = 8'h00;
            7'd37: begin
                case (row)
                    3'd0: pixels = 8'hC4;
                    3'd1: pixels = 8'hC8;
                    3'd2: pixels = 8'h10;
                    3'd3: pixels = 8'h20;
                    3'd4: pixels = 8'h40;
                    3'd5: pixels = 8'h8C;
                    3'd6: pixels = 8'h0C;
                    default: pixels = 8'h00;
                endcase
            end
            7'd40: begin
                case (row)
                    3'd0: pixels = 8'h18;
                    3'd1: pixels = 8'h30;
                    3'd2: pixels = 8'h60;
                    3'd3: pixels = 8'h60;
                    3'd4: pixels = 8'h60;
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'h18;
                    default: pixels = 8'h00;
                endcase
            end
            7'd41: begin
                case (row)
                    3'd0: pixels = 8'h60;
                    3'd1: pixels = 8'h30;
                    3'd2: pixels = 8'h18;
                    3'd3: pixels = 8'h18;
                    3'd4: pixels = 8'h18;
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'h60;
                    default: pixels = 8'h00;
                endcase
            end
            7'd45: begin
                case (row)
                    3'd3: pixels = 8'h7C;
                    default: pixels = 8'h00;
                endcase
            end
            7'd46: begin
                case (row)
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'h30;
                    default: pixels = 8'h00;
                endcase
            end
            7'd47: begin
                case (row)
                    3'd0: pixels = 8'h04;
                    3'd1: pixels = 8'h08;
                    3'd2: pixels = 8'h10;
                    3'd3: pixels = 8'h20;
                    3'd4: pixels = 8'h40;
                    3'd5: pixels = 8'h80;
                    3'd6: pixels = 8'h80;
                    default: pixels = 8'h00;
                endcase
            end
            7'd58: begin
                case (row)
                    3'd1: pixels = 8'h30;
                    3'd2: pixels = 8'h30;
                    3'd4: pixels = 8'h30;
                    3'd5: pixels = 8'h30;
                    default: pixels = 8'h00;
                endcase
            end

            7'd48: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hDC;
                    3'd3: pixels = 8'hEC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd49: begin
                case (row)
                    3'd0: pixels = 8'h30;
                    3'd1: pixels = 8'h70;
                    3'd2: pixels = 8'h30;
                    3'd3: pixels = 8'h30;
                    3'd4: pixels = 8'h30;
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'hFC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd50: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'h0C;
                    3'd3: pixels = 8'h38;
                    3'd4: pixels = 8'h60;
                    3'd5: pixels = 8'hC0;
                    3'd6: pixels = 8'hFC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd51: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'h0C;
                    3'd3: pixels = 8'h38;
                    3'd4: pixels = 8'h0C;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd52: begin
                case (row)
                    3'd0: pixels = 8'h1C;
                    3'd1: pixels = 8'h3C;
                    3'd2: pixels = 8'h6C;
                    3'd3: pixels = 8'hCC;
                    3'd4: pixels = 8'hFE;
                    3'd5: pixels = 8'h0C;
                    3'd6: pixels = 8'h0C;
                    default: pixels = 8'h00;
                endcase
            end
            7'd53: begin
                case (row)
                    3'd0: pixels = 8'hFC;
                    3'd1: pixels = 8'hC0;
                    3'd2: pixels = 8'hF8;
                    3'd3: pixels = 8'h0C;
                    3'd4: pixels = 8'h0C;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd54: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hC0;
                    3'd2: pixels = 8'hF8;
                    3'd3: pixels = 8'hCC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd55: begin
                case (row)
                    3'd0: pixels = 8'hFC;
                    3'd1: pixels = 8'h0C;
                    3'd2: pixels = 8'h18;
                    3'd3: pixels = 8'h30;
                    3'd4: pixels = 8'h30;
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'h30;
                    default: pixels = 8'h00;
                endcase
            end
            7'd56: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'h78;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd57: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'h7C;
                    3'd4: pixels = 8'h0C;
                    3'd5: pixels = 8'h18;
                    3'd6: pixels = 8'h70;
                    default: pixels = 8'h00;
                endcase
            end

            7'd65: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hFC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'hCC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd67: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hC0;
                    3'd3: pixels = 8'hC0;
                    3'd4: pixels = 8'hC0;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd68: begin
                case (row)
                    3'd0: pixels = 8'hF8;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hCC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'hF8;
                    default: pixels = 8'h00;
                endcase
            end
            7'd69: begin
                case (row)
                    3'd0: pixels = 8'hFC;
                    3'd1: pixels = 8'hC0;
                    3'd2: pixels = 8'hC0;
                    3'd3: pixels = 8'hF8;
                    3'd4: pixels = 8'hC0;
                    3'd5: pixels = 8'hC0;
                    3'd6: pixels = 8'hFC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd70: begin
                case (row)
                    3'd0: pixels = 8'hFC;
                    3'd1: pixels = 8'hC0;
                    3'd2: pixels = 8'hC0;
                    3'd3: pixels = 8'hF8;
                    3'd4: pixels = 8'hC0;
                    3'd5: pixels = 8'hC0;
                    3'd6: pixels = 8'hC0;
                    default: pixels = 8'h00;
                endcase
            end
            7'd71: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hC0;
                    3'd3: pixels = 8'hDC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd72: begin
                case (row)
                    3'd0: pixels = 8'hCC;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hFC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'hCC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd73: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'h30;
                    3'd2: pixels = 8'h30;
                    3'd3: pixels = 8'h30;
                    3'd4: pixels = 8'h30;
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd74: begin
                case (row)
                    3'd0: pixels = 8'h3C;
                    3'd1: pixels = 8'h18;
                    3'd2: pixels = 8'h18;
                    3'd3: pixels = 8'h18;
                    3'd4: pixels = 8'hD8;
                    3'd5: pixels = 8'hD8;
                    3'd6: pixels = 8'h70;
                    default: pixels = 8'h00;
                endcase
            end
            7'd75: begin
                case (row)
                    3'd0: pixels = 8'hCC;
                    3'd1: pixels = 8'hD8;
                    3'd2: pixels = 8'hF0;
                    3'd3: pixels = 8'hE0;
                    3'd4: pixels = 8'hF0;
                    3'd5: pixels = 8'hD8;
                    3'd6: pixels = 8'hCC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd76: begin
                case (row)
                    3'd0: pixels = 8'hC0;
                    3'd1: pixels = 8'hC0;
                    3'd2: pixels = 8'hC0;
                    3'd3: pixels = 8'hC0;
                    3'd4: pixels = 8'hC0;
                    3'd5: pixels = 8'hC0;
                    3'd6: pixels = 8'hFC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd77: begin
                case (row)
                    3'd0: pixels = 8'hC6;
                    3'd1: pixels = 8'hEE;
                    3'd2: pixels = 8'hFE;
                    3'd3: pixels = 8'hD6;
                    3'd4: pixels = 8'hC6;
                    3'd5: pixels = 8'hC6;
                    3'd6: pixels = 8'hC6;
                    default: pixels = 8'h00;
                endcase
            end
            7'd78: begin
                case (row)
                    3'd0: pixels = 8'hCC;
                    3'd1: pixels = 8'hEC;
                    3'd2: pixels = 8'hFC;
                    3'd3: pixels = 8'hFC;
                    3'd4: pixels = 8'hDC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'hCC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd79: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hCC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd80: begin
                case (row)
                    3'd0: pixels = 8'hF8;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hF8;
                    3'd4: pixels = 8'hC0;
                    3'd5: pixels = 8'hC0;
                    3'd6: pixels = 8'hC0;
                    default: pixels = 8'h00;
                endcase
            end
            7'd81: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hCC;
                    3'd4: pixels = 8'hDC;
                    3'd5: pixels = 8'h78;
                    3'd6: pixels = 8'h1C;
                    default: pixels = 8'h00;
                endcase
            end
            7'd82: begin
                case (row)
                    3'd0: pixels = 8'hF8;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hF8;
                    3'd4: pixels = 8'hD8;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'hCC;
                    default: pixels = 8'h00;
                endcase
            end
            7'd83: begin
                case (row)
                    3'd0: pixels = 8'h78;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hC0;
                    3'd3: pixels = 8'h78;
                    3'd4: pixels = 8'h0C;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd84: begin
                case (row)
                    3'd0: pixels = 8'hFC;
                    3'd1: pixels = 8'h30;
                    3'd2: pixels = 8'h30;
                    3'd3: pixels = 8'h30;
                    3'd4: pixels = 8'h30;
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'h30;
                    default: pixels = 8'h00;
                endcase
            end
            7'd85: begin
                case (row)
                    3'd0: pixels = 8'hCC;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hCC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'hCC;
                    3'd6: pixels = 8'h78;
                    default: pixels = 8'h00;
                endcase
            end
            7'd86: begin
                case (row)
                    3'd0: pixels = 8'hCC;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'hCC;
                    3'd4: pixels = 8'hCC;
                    3'd5: pixels = 8'h78;
                    3'd6: pixels = 8'h30;
                    default: pixels = 8'h00;
                endcase
            end
            7'd87: begin
                case (row)
                    3'd0: pixels = 8'hC6;
                    3'd1: pixels = 8'hC6;
                    3'd2: pixels = 8'hC6;
                    3'd3: pixels = 8'hD6;
                    3'd4: pixels = 8'hFE;
                    3'd5: pixels = 8'hEE;
                    3'd6: pixels = 8'hC6;
                    default: pixels = 8'h00;
                endcase
            end
            7'd89: begin
                case (row)
                    3'd0: pixels = 8'hCC;
                    3'd1: pixels = 8'hCC;
                    3'd2: pixels = 8'hCC;
                    3'd3: pixels = 8'h78;
                    3'd4: pixels = 8'h30;
                    3'd5: pixels = 8'h30;
                    3'd6: pixels = 8'h30;
                    default: pixels = 8'h00;
                endcase
            end
            7'd90: begin
                case (row)
                    3'd0: pixels = 8'hFC;
                    3'd1: pixels = 8'h0C;
                    3'd2: pixels = 8'h18;
                    3'd3: pixels = 8'h30;
                    3'd4: pixels = 8'h60;
                    3'd5: pixels = 8'hC0;
                    3'd6: pixels = 8'hFC;
                    default: pixels = 8'h00;
                endcase
            end
            default: pixels = 8'h00;
        endcase
    end
endmodule
