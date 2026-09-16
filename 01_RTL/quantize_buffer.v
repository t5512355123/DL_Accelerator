module quantize_buffer #(
           parameter VS_int4 = 64,      // Vector Size
           parameter VL = 16            // Vector Lanes
       )(
           input wire i_clk,

           // write port
           input wire i_we,
           input wire [6 -1 :0 ] i_w_addr,
           input wire [16* 16 -1 :0] i_w_data,

           // read port
           input wire [6 -1 :0 ] i_r_addr,
           output reg [16* 16 -1 :0] o_r_data
       );
// integer i;
// reg signed [16 -1 :0] mem [0 : VS_int4 * VL -1];

// always @(posedge i_clk)
// begin
//     if (i_we)
//     begin
//         for (i = 0; i < 16; i = i + 1)
//         begin
//             mem[i_w_addr + i* 64 ] <= i_w_data[ i*16 +: 16 ];
//         end
//     end
//     for (i = 0; i < 16; i = i + 1)
//     begin
//         o_r_data[ i*16 +: 16 ] <= mem[i_r_addr + i* 64 ];
//     end
// end

reg [16* 16 -1 :0] mem [0 : VS_int4 -1];

always @(posedge i_clk)
begin
    if (i_we)
    begin
        mem[i_w_addr] <= i_w_data;
    end
    o_r_data <= mem[i_r_addr];
end

endmodule
