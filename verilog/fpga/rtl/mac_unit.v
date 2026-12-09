// Operasi Multiply-Accumulate (INT8 x INT8 -> akumulasi 24-bit)
module mac_unit (
    input  wire               clk,
    input  wire               rst,
    input  wire               clear_acc, // Reset akumulator untuk pixel baru
    input  wire               en,        // Enable perhitungan
    input  wire signed [7:0]  pixel_in,  // Input gambar (INT8)
    input  wire signed [7:0]  weight_in, // Bobot CNN (INT8)
    output reg  signed [23:0] acc_out    // Hasil akumulasi
);
    wire signed [15:0] mult_res;
    assign mult_res = pixel_in * weight_in;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            acc_out <= 24'sd0;
        end else if (clear_acc) begin
            acc_out <= 24'sd0;
        end else if (en) begin
            acc_out <= acc_out + mult_res;
        end
    end
endmodule
