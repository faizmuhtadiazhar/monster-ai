`timescale 1ns/1ps

module tb_monster_fsm;
    reg        clk;
    reg        rst_n;
    reg        feed_btn_n;
    reg        sleep_btn_n;
    reg  [2:0] cnn_class;

    wire [2:0] stage;
    wire [1:0] mood;
    wire [7:0] hp;
    wire [7:0] energy;

    // Instansiasi Monster FSM
    monster_fsm uut (
        .clk         (clk),
        .rst_n       (rst_n),
        .feed_btn_n  (feed_btn_n),
        .sleep_btn_n (sleep_btn_n),
        .cnn_class   (cnn_class),
        .stage       (stage),
        .mood        (mood),
        .hp          (hp),
        .energy      (energy)
    );

    // Clock 50 MHz (periode 20 ns)
    always #10 clk = ~clk;

    // Task bantuan untuk simulasi tekan tombol Active-Low
    task press_feed(input [2:0] elem_class);
        begin
            cnn_class  = elem_class;
            @(negedge clk);
            feed_btn_n = 1'b0; // Tekan tombol
            repeat(3) @(negedge clk);
            feed_btn_n = 1'b1; // Lepas tombol
            repeat(3) @(negedge clk);
        end
    endtask

    task press_sleep;
        begin
            @(negedge clk);
            sleep_btn_n = 1'b0; // Tekan tombol
            repeat(3) @(negedge clk);
            sleep_btn_n = 1'b1; // Lepas tombol
            repeat(3) @(negedge clk);
        end
    endtask

    initial begin
        // Inisialisasi awal (semua tombol Active-Low = 1 / tidak ditekan)
        clk         = 0;
        rst_n       = 0;
        feed_btn_n  = 1;
        sleep_btn_n = 1;
        cnn_class   = 3'd0;

        // Lepas reset
        #30;
        rst_n = 1;
        #20;
        $display("[AWAL]    Stage=%0d (0:EGG)  | Mood=%0d (0:NORM)  | HP=%0d | Energy=%0d", stage, mood, hp, energy);

        // --- SKENARIO 1: Kasih FIRE 3x sampai evolusi ---
        press_feed(3'd0); // Feed 1 (FIRE)
        $display("[FIRE 1]  Stage=%0d (0:EGG)  | Mood=%0d (1:HAPPY) | HP=%0d | Energy=%0d", stage, mood, hp, energy);

        press_feed(3'd0); // Feed 2 (FIRE)
        $display("[FIRE 2]  Stage=%0d (0:EGG)  | Mood=%0d (1:HAPPY) | HP=%0d | Energy=%0d", stage, mood, hp, energy);

        press_feed(3'd0); // Feed 3 (FIRE) -> Harusnya evolusi ke Stage 1 (FIRE)
        $display("[FIRE 3]  Stage=%0d (1:FIRE) | Mood=%0d (1:HAPPY) | HP=%0d | Energy=%0d", stage, mood, hp, energy);

        // --- SKENARIO 2: Kasih ROCK (4) -> Harusnya ANGRY & HP berkurang 10 ---
        press_feed(3'd4);
        $display("[ROCK]    Stage=%0d (1:FIRE) | Mood=%0d (2:ANGRY) | HP=%0d | Energy=%0d", stage, mood, hp, energy);

        // --- SKENARIO 3: Tekan SLEEP -> Harusnya SLEEPY & Energy naik 20 ---
        press_sleep();
        $display("[SLEEP]   Stage=%0d (1:FIRE) | Mood=%0d (3:SLEEP) | HP=%0d | Energy=%0d", stage, mood, hp, energy);

        #40;
        $stop;
    end
endmodule
