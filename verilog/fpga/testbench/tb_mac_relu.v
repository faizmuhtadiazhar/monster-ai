`timescale 1ns/1ps

module tb_mac_relu;
    reg                clk;
    reg                rst;
    reg                clear_acc;
    reg                en;
    reg  signed [7:0]  pixel_in;
    reg  signed [7:0]  weight_in;
    
    wire signed [23:0] acc_out;
    wire signed [23:0] relu_out;

    // Instansiasi MAC Unit
    mac_unit uut_mac (
        .clk       (clk),
        .rst       (rst),
        .clear_acc (clear_acc),
        .en        (en),
        .pixel_in  (pixel_in),
        .weight_in (weight_in),
        .acc_out   (acc_out)
    );

    // Instansiasi ReLU (input langsung dari output MAC)
    relu #(.WIDTH(24)) uut_relu (
        .data_in   (acc_out),
        .data_out  (relu_out)
    );

    // Clock 100 MHz (periode 10 ns)
    always #5 clk = ~clk;

    initial begin
        // Inisialisasi awal
        clk       = 0;
        rst       = 1;
        clear_acc = 0;
        en        = 0;
        pixel_in  = 0;
        weight_in = 0;

        // Lepas reset
        #15;
        rst = 0;

        // --- KASUS 1: Hasil Akumulasi Positif ---
        // Siklus 1: 10 * 5 = 50
        @(negedge clk);
        en        = 1;
        pixel_in  = 8'sd10;
        weight_in = 8'sd5;

        // Siklus 2: 50 + (4 * -2) = 42
        @(negedge clk);
        pixel_in  = 8'sd4;
        weight_in = -8'sd2;

        // Matikan enable & cek hasil di Transcript
        @(negedge clk);
        en = 0;
        #1;
        $display("[KASUS 1] MAC = %0d (Harapan: 42) | ReLU = %0d (Harapan: 42)", acc_out, relu_out);

        // --- KASUS 2: Hasil Akumulasi Negatif (Uji ReLU) ---
        // Reset akumulator untuk perhitungan baru
        @(negedge clk);
        clear_acc = 1;
        @(negedge clk);
        clear_acc = 0;

        // Siklus 1: 10 * -5 = -50
        en        = 1;
        pixel_in  = 8'sd10;
        weight_in = -8'sd5;

        // Matikan enable & cek hasil
        @(negedge clk);
        en = 0;
        #1;
        $display("[KASUS 2] MAC = %0d (Harapan: -50) | ReLU = %0d (Harapan: 0)", acc_out, relu_out);

        #20;
        $stop;
    end
endmodule
