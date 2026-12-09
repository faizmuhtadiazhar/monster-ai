`timescale 1ns/1ps

module tb_classifier;
    reg                clk;
    reg                rst;
    reg                en;
    reg  signed [23:0] score_fire;
    reg  signed [23:0] score_water;
    reg  signed [23:0] score_electric;
    reg  signed [23:0] score_plant;
    reg  signed [23:0] score_rock;

    wire [2:0]         predicted_class;
    wire               valid_out;

    classifier #(.WIDTH(24)) uut (
        .clk             (clk),
        .rst             (rst),
        .en              (en),
        .score_fire      (score_fire),
        .score_water     (score_water),
        .score_electric  (score_electric),
        .score_plant     (score_plant),
        .score_rock      (score_rock),
        .predicted_class (predicted_class),
        .valid_out       (valid_out)
    );

    // Clock 100 MHz
    always #5 clk = ~clk;

    initial begin
        clk = 0; rst = 1; en = 0;
        score_fire = 0; score_water = 0; score_electric = 0; score_plant = 0; score_rock = 0;

        #15;
        rst = 0;

        // --- TEST 1: ELECTRIC menang (Skor 120) ---
        @(negedge clk);
        en = 1;
        score_fire     = 24'sd10;
        score_water    = 24'sd45;
        score_electric = 24'sd120;
        score_plant    = -24'sd5;
        score_rock     = 24'sd30;
        @(negedge clk);
        en = 0;
        #1;
        $display("[TEST 1] Prediksi = %0d (Harapan: 2 / ELECTRIC) | Valid = %0b", predicted_class, valid_out);

        // --- TEST 2: Semua skor negatif, ROCK paling besar (-2) ---
        @(negedge clk);
        en = 1;
        score_fire     = -24'sd50;
        score_water    = -24'sd20;
        score_electric = -24'sd100;
        score_plant    = -24'sd15;
        score_rock     = -24'sd2;
        @(negedge clk);
        en = 0;
        #1;
        $display("[TEST 2] Prediksi = %0d (Harapan: 4 / ROCK)     | Valid = %0b", predicted_class, valid_out);

        // --- TEST 3: FIRE menang (Skor 88) ---
        @(negedge clk);
        en = 1;
        score_fire     = 24'sd88;
        score_water    = 24'sd12;
        score_electric = 24'sd40;
        score_plant    = 24'sd87;
        score_rock     = 24'sd0;
        @(negedge clk);
        en = 0;
        #1;
        $display("[TEST 3] Prediksi = %0d (Harapan: 0 / FIRE)     | Valid = %0b", predicted_class, valid_out);

        #20;
        $stop;
    end
endmodule
