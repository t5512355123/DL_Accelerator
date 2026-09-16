module softmax_buffer #(
           parameter N = 128,
           parameter VL = 16     // Vector Lanes
       )(
           input wire i_clk,

           // write port
           input wire i_we,
           input wire [$clog2(N) -1 :0 ] i_waddr,
           input wire [16* 16 -1 :0] i_wdata,

           // read port
           input wire [$clog2(N) -1 :0 ] i_raddr,
           output reg [16* 16 -1 :0] o_rdata
       );

// integer i;
// reg signed [16 -1 :0] mem [0 : VL * N -1];

// always @(posedge i_clk)
// begin
//     if (i_we)
//     begin
//         for (i = 0; i < 16; i = i + 1)
//         begin
//             mem[i_waddr + i* N ] <= i_wdata[ i*16 +: 16 ];
//         end
//     end
//     for (i = 0; i < 16; i = i + 1)
//     begin
//         o_rdata[ i*16 +: 16 ] <= mem[i_raddr + i* N ];
//     end
// end

reg [16 *16 -1 :0] mem [0 :N -1];

always @(posedge i_clk)
begin
    if (i_we)
    begin
        mem[i_waddr] <= i_wdata;
    end
    o_rdata <= mem[i_raddr];
end

endmodule
