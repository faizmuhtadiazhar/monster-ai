`timescale 1ns/1ps

module tb_conv_pool;
    // Sinyal untuk Conv Engine
    reg                clk;
    reg                rst;
    reg                en;
    reg  signed [7:0]  p00, p01, p02;
    reg  signed [7:0]  p10, p11, p12;
    reg  signed [7:0]  p20, p21, p22;
    reg  signed [7:0]  w00, w01, w02;
    reg  signed [7:0]  w10, w11, w12;
    reg  signed [7:0]  w20, w21, w22;
    reg  signed [23:0] bias;

    wire signed [23:0] conv_out;
    wire               valid_out;

    // Sinyal untuk MaxPool
    reg  signed [23:0] in_00, in_01, in_10, in_11;
    wire signed [23:0] max_out;

    // Instansiasi Conv Engine
    conv_engine uut_conv (
        .clk       (clk),
        .rst       (rst),
        .en        (en),
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .w00(w00), .w01(w01), .w02(w02),
        .w10(w10), .w11(w11), .w12(w12),
        .w20(w20), .w21(w21), .w22(w22),
        .bias      (bias),
        .conv_out  (conv_out),
        .valid_out (valid_out)
    );

    // Instansiasi MaxPool 2x2
    maxpool #(.WIDTH(24)) uut_pool (
        .in_00   (in_00),
        .in_01   (in_01),
        .in_10   (in_10),
        .in_11   (in_11),
        .max_out (max_out)
    );

    // Clock 100 MHz (periode 10 ns)
    always #5 clk = ~clk;

    initial begin
        // Inisialisasi awal
        clk   = 0;
        rst   = 1;
        en    = 0;
        bias  = 0;
        p00=0; p01=0; p02=0; p10=0; p11=0; p12=0; p20=0; p21=0; p22=0;
        w00=0; w01=0; w02=0; w10=0; w11=0; w12=0; w20=0; w21=0; w22=0;
        in_00=0; in_01=0; in_10=0; in_11=0;

        // Lepas reset
        #15;
        rst = 0;

        // --- TEST 1: CONV ENGINE (Hasil Positif) ---
        // 9 pixel bernilai 10, 9 weight bernilai 1, bias = 5
        // Harapan: 9 * (10 * 1) + 5 = 95
        @(negedge clk);
        en = 1;
        p00=8'sd10; p01=8'sd10; p02=8'sd10;
        p10=8'sd10; p11=8'sd10; p12=8'sd10;
        p20=8'sd10; p21=8'sd10; p22=8'sd10;

        w00=8'sd1;  w01=8'sd1;  w02=8'sd1;
        w10=8'sd1;  w11=8'sd1;  w12=8'sd1;
        w20=8'sd1;  w21=8'sd1;  w22=8'sd1;
        bias = 24'sd5;

        @(negedge clk);
        en = 0;
        #1;
        $display("[CONV 1] Out = %0d (Harapan: 95)  | Valid = %0b", conv_out, valid_out);

        // --- TEST 2: CONV ENGINE (Hasil Negatif) ---
        // 9 pixel bernilai 5, 9 weight bernilai -2, bias = 10
        // Harapan: 9 * (5 * -2) + 10 = -90 + 10 = -80
        @(negedge clk);
        en = 1;
        p00=8'sd5;  p01=8'sd5;  p02=8'sd5;
        p10=8'sd5;  p11=8'sd5;  p12=8'sd5;
        p20=8'sd5;  p21=8'sd5;  p22=8'sd5;

        w00=-8'sd2; w01=-8'sd2; w02=-8'sd2;
        w10=-8'sd2; w11=-8'sd2; w12=-8'sd2;
        w20=-8'sd2; w21=-8'sd2; w22=-8'sd2;
        bias = 24'sd10;

        @(negedge clk);
        en = 0;
        #1;
        $display("[CONV 2] Out = %0d (Harapan: -80) | Valid = %0b", conv_out, valid_out);

        // --- TEST 3: MAXPOOL 2x2 (Angka Positif) ---
        #10;
        in_00 = 24'sd12;
        in_01 = 24'sd95;
        in_10 = 24'sd40;
        in_11 = 24'sd7;
        #5;
        $display("[POOL 1] Max = %0d (Harapan: 95)", max_out);

        // --- TEST 4: MAXPOOL 2x2 (Angka Negatif) ---
        #10;
        in_00 = -24'sd80;
        in_01 = -24'sd10;
        in_10 = -24'sd5;
        in_11 = -24'sd100;
        #5;
        $display("[POOL 2] Max = %0d (Harapan: -5)", max_out);

        #20;
        $stop;
    end
endmodule
