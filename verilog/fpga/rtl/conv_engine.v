// 3x3 Convolution Engine (INT8 x INT8 + Bias -> 24-bit Signed)
module conv_engine (
    input  wire               clk,
    input  wire               rst,
    input  wire               en,
    // 9 Pixel Input (Jendela 3x3)
    input  wire signed [7:0]  p00, p01, p02,
    input  wire signed [7:0]  p10, p11, p12,
    input  wire signed [7:0]  p20, p21, p22,
    // 9 Weight Input (Kernel 3x3)
    input  wire signed [7:0]  w00, w01, w02,
    input  wire signed [7:0]  w10, w11, w12,
    input  wire signed [7:0]  w20, w21, w22,
    // Bias
    input  wire signed [23:0] bias,
    // Output
    output reg  signed [23:0] conv_out,
    output reg                valid_out
);
    // Perkalian paralel 9 elemen (INT8 * INT8 = 16-bit signed)
    wire signed [15:0] m00 = p00 * w00;
    wire signed [15:0] m01 = p01 * w01;
    wire signed [15:0] m02 = p02 * w02;
    wire signed [15:0] m10 = p10 * w10;
    wire signed [15:0] m11 = p11 * w11;
    wire signed [15:0] m12 = p12 * w12;
    wire signed [15:0] m20 = p20 * w20;
    wire signed [15:0] m21 = p21 * w21;
    wire signed [15:0] m22 = p22 * w22;

    // Penjumlahan seluruh hasil perkalian + bias
    wire signed [23:0] sum_all;
    assign sum_all = m00 + m01 + m02 +
                     m10 + m11 + m12 +
                     m20 + m21 + m22 + bias;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            conv_out  <= 24'sd0;
            valid_out <= 1'b0;
        end else if (en) begin
            conv_out  <= sum_all;
            valid_out <= 1'b1;
        end else begin
            valid_out <= 1'b0;
        end
    end
endmodule
