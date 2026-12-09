// 2x2 Max Pooling (Signed, default 24-bit mengikuti output ReLU)
module maxpool #(
    parameter WIDTH = 24
)(
    input  wire signed [WIDTH-1:0] in_00,
    input  wire signed [WIDTH-1:0] in_01,
    input  wire signed [WIDTH-1:0] in_10,
    input  wire signed [WIDTH-1:0] in_11,
    output wire signed [WIDTH-1:0] max_out
);
    wire signed [WIDTH-1:0] max_top;
    wire signed [WIDTH-1:0] max_bot;

    assign max_top = (in_00 > in_01) ? in_00 : in_01;
    assign max_bot = (in_10 > in_11) ? in_10 : in_11;
    assign max_out = (max_top > max_bot) ? max_top : max_bot;
endmodule
