// Logika Status, Mood, dan Evolusi MONSTER.AI
module monster_fsm (
    input  wire       clk,         // Clock 50 MHz DE10-Standard
    input  wire       rst_n,       // Active-Low Reset (KEY[0])
    input  wire       feed_btn_n,  // Active-Low Tombol Feed/Scan (KEY[1])
    input  wire       sleep_btn_n, // Active-Low Tombol Sleep (KEY[2])
    input  wire [2:0] cnn_class,   // Input Kelas CNN (sementara pakai SW[2:0])
                                   // 0:FIRE, 1:WATER, 2:ELECTRIC, 3:PLANT, 4:ROCK
    output reg  [2:0] stage,       // 0:EGG, 1:FIRE, 2:WATER, 3:ELECTRIC, 4:PLANT
    output reg  [1:0] mood,        // 0:NORMAL, 1:HAPPY, 2:ANGRY, 3:SLEEPY
    output reg  [7:0] hp,          // 0 - 100
    output reg  [7:0] energy       // 0 - 100
);

    // Definisi Kelas Input CNN
    localparam CLS_FIRE     = 3'd0;
    localparam CLS_WATER    = 3'd1;
    localparam CLS_ELECTRIC = 3'd2;
    localparam CLS_PLANT    = 3'd3;
    localparam CLS_ROCK     = 3'd4;

    // Definisi Stage Evolusi Monster
    localparam STG_EGG      = 3'd0;
    localparam STG_FIRE     = 3'd1;
    localparam STG_WATER    = 3'd2;
    localparam STG_ELECTRIC = 3'd3;
    localparam STG_PLANT    = 3'd4;

    // Definisi Mood
    localparam MOOD_NORMAL  = 2'd0;
    localparam MOOD_HAPPY   = 2'd1;
    localparam MOOD_ANGRY   = 2'd2;
    localparam MOOD_SLEEPY  = 2'd3;

    // Poin Evolusi (Affinity) tiap elemen
    reg [3:0] fire_xp, water_xp, elec_xp, plant_xp;

    // Edge detector agar 1x tekan tombol hanya terhitung 1x aksi
    reg feed_d1, feed_d2;
    reg sleep_d1, sleep_d2;
    wire feed_pulse  = (feed_d2 == 1'b1) && (feed_d1 == 1'b0);   // Falling edge (Active-Low)
    wire sleep_pulse = (sleep_d2 == 1'b1) && (sleep_d1 == 1'b0); // Falling edge (Active-Low)

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            feed_d1  <= 1'b1; feed_d2  <= 1'b1;
            sleep_d1 <= 1'b1; sleep_d2 <= 1'b1;
        end else begin
            feed_d1  <= feed_btn_n;  feed_d2  <= feed_d1;
            sleep_d1 <= sleep_btn_n; sleep_d2 <= sleep_d1;
        end
    end

    // Logika Utama FSM Monster
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            stage    <= STG_EGG;
            mood     <= MOOD_NORMAL;
            hp       <= 8'd100;
            energy   <= 8'd50;
            fire_xp  <= 4'd0;
            water_xp <= 4'd0;
            elec_xp  <= 4'd0;
            plant_xp <= 4'd0;
        end else begin
            // Aksi 1: Tombol FEED ditekan (membaca hasil kelas CNN)
            if (feed_pulse) begin
                case (cnn_class)
                    CLS_FIRE: begin
                        fire_xp <= fire_xp + 4'd1;
                        mood    <= MOOD_HAPPY;
                        energy  <= (energy <= 8'd90) ? (energy + 8'd10) : 8'd100;
                        if (stage == STG_EGG && fire_xp >= 4'd2) // Evolusi di feed ke-3
                            stage <= STG_FIRE;
                    end

                    CLS_WATER: begin
                        water_xp <= water_xp + 4'd1;
                        mood     <= MOOD_HAPPY;
                        energy   <= (energy <= 8'd90) ? (energy + 8'd10) : 8'd100;
                        if (stage == STG_EGG && water_xp >= 4'd2)
                            stage <= STG_WATER;
                    end

                    CLS_ELECTRIC: begin
                        elec_xp <= elec_xp + 4'd1;
                        mood    <= MOOD_HAPPY;
                        energy  <= (energy <= 8'd90) ? (energy + 8'd10) : 8'd100;
                        if (stage == STG_EGG && elec_xp >= 4'd2)
                            stage <= STG_ELECTRIC;
                    end

                    CLS_PLANT: begin
                        plant_xp <= plant_xp + 4'd1;
                        mood     <= MOOD_HAPPY;
                        energy   <= (energy <= 8'd90) ? (energy + 8'd10) : 8'd100;
                        if (stage == STG_EGG && plant_xp >= 4'd2)
                            stage <= STG_PLANT;
                    end

                    CLS_ROCK: begin
                        // Dikasih batu -> Monster marah & HP berkurang
                        mood <= MOOD_ANGRY;
                        hp   <= (hp >= 8'd10) ? (hp - 8'd10) : 8'd0;
                    end

                    default: mood <= MOOD_NORMAL;
                endcase
            end
            // Aksi 2: Tombol SLEEP ditekan
            else if (sleep_pulse) begin
                mood   <= MOOD_SLEEPY;
                energy <= (energy <= 8'd80) ? (energy + 8'd20) : 8'd100;
            end
        end
    end
endmodule
