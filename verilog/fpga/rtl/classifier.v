// Argmax 5 Kelas Elemen (Signed 24-bit)
module classifier #(
    parameter WIDTH = 24
)(
    input  wire                    clk,
    input  wire                    rst,
    input  wire                    en,
    input  wire signed [WIDTH-1:0] score_fire,     // Kelas 0
    input  wire signed [WIDTH-1:0] score_water,    // Kelas 1
    input  wire signed [WIDTH-1:0] score_electric, // Kelas 2
    input  wire signed [WIDTH-1:0] score_plant,    // Kelas 3
    input  wire signed [WIDTH-1:0] score_rock,     // Kelas 4
    output reg  [2:0]              predicted_class,
    output reg                     valid_out
);
    reg signed [WIDTH-1:0] max_val;
    reg [2:0]              max_idx;

    // Logika kombinasional untuk mencari skor tertinggi
    always @(*) begin
        max_val = score_fire;
        max_idx = 3'd0;

        if (score_water > max_val) begin
            max_val = score_water;
            max_idx = 3'd1;
        end
        if (score_electric > max_val) begin
            max_val = score_electric;
            max_idx = 3'd2;
        end
        if (score_plant > max_val) begin
            max_val = score_plant;
            max_idx = 3'd3;
        end
        if (score_rock > max_val) begin
            max_val = score_rock;
            max_idx = 3'd4;
        end
    end

    // Simpan hasil ke register saat enable aktif
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            predicted_class <= 3'd0;
            valid_out       <= 1'b0;
        end else if (en) begin
            predicted_class <= max_idx;
            valid_out       <= 1'b1;
        end else begin
            valid_out       <= 1'b0;
        end
    end
endmodule
