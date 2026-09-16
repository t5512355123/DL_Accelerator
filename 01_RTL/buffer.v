module buffer #(
           parameter N = 128,
           parameter VS_int4 = 64,     // Vector Size
           parameter VL = 16     // Vector Lanes
       )(
           input wire i_clk,
           input wire i_rst_n,

           // for quantize buffer - write port
           input wire i_truncated_valid,
           input wire [256 -1 :0] i_truncated,
           input wire [6 -1 :0 ] i_vs_cnt,
           // for quantize buffer - read port
           input wire [6 -1 :0 ] i_r_addr,
           output wire [16 *16 -1 :0] o_r_data,

           // for softmax buffer - write port
           input wire [$clog2(N) -1 :0] i_softmax_n_cnt,
           // for softmax buffer - read port
           input wire [$clog2(N) -1 :0 ] i_softmax_raddr,
           output wire [16 *16 -1 :0]    o_softmax_rdata
       );


quantize_buffer #(
                    .VS_int4(VS_int4),
                    .VL(VL)
                ) u_quantize_buffer (
                    .i_clk(i_clk),

                    // write port
                    .i_w_addr(i_vs_cnt),
                    .i_we(i_truncated_valid),
                    .i_w_data(i_truncated),

                    // read port
                    .i_r_addr(i_r_addr),
                    .o_r_data(o_r_data)
                );

softmax_buffer #(
                   .N(N),
                   .VL(VL)
               ) u_softmax_buffer (
                   .i_clk(i_clk),

                   // write port
                   .i_we(i_truncated_valid),
                   .i_waddr(i_softmax_n_cnt),
                   .i_wdata(i_truncated),

                   // read port
                   .i_raddr(i_softmax_raddr),
                   .o_rdata(o_softmax_rdata)
               );

endmodule
