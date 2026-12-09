module de10_monster_test (
    input  wire       CLOCK_50,
    input  wire [2:0] KEY,   // KEY[0]=Reset, KEY[1]=Feed, KEY[2]=Sleep (Active Low)
    input  wire [2:0] SW,    // SW[2:0] = Simulasi cnn_class (0..4)
    output wire [9:0] LEDR   // Indikator LED Merah
);
    // 1. Clock Divider: 50 MHz -> ~1 Hz (kedip tiap ~0.5 detik)
    reg [24:0] cnt;
    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0])
            cnt <= 25'd0;
        else
            cnt <= cnt + 25'd1;
    end
    wire slow_clk = cnt[24];

    // 2. Sinyal output dari monster_fsm
    wire [2:0] stage;
    wire [1:0] mood;
    wire [7:0] hp;
    wire [7:0] energy;

    // 3. Instansiasi monster_fsm
    monster_fsm uut (
        .clk         (slow_clk),
        .rst_n       (KEY[0]),
        .feed_btn_n  (KEY[1]),
        .sleep_btn_n (KEY[2]),
        .cnn_class   (SW[2:0]),
        .stage       (stage),
        .mood        (mood),
        .hp          (hp),
        .energy      (energy)
    );

    // 4. Mapping ke 10 LED Merah DE10-Standard
    assign LEDR[2:0] = stage;       // LEDR 0..2 : Tahap Evolusi (Stage)
    assign LEDR[4:3] = mood;        // LEDR 3..4 : Mood Monster
    assign LEDR[8:5] = hp[7:4];     // LEDR 5..8 : Indikator kasar HP (4-bit atas)
    assign LEDR[9]   = slow_clk;    // LEDR 9    : Kedip tanda clock jalan
endmodule
