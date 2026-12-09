// Fungsi Aktivasi ReLU
module relu #(
    parameter WIDTH = 24
)(
    input  wire signed [WIDTH-1:0] data_in,
    output wire signed [WIDTH-1:0] data_out
);
    // Jika bit tanda (MSB) bernilai 1 (negatif), keluarkan 0
    assign data_out = (data_in[WIDTH-1] == 1'b1) ? {WIDTH{1'b0}} : data_in;
endmodule
