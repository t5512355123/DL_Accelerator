module softmax #(
           parameter N = 128,
           parameter VL = 16     // Vector Lanesz
       )(
           input i_clk,
           input i_rst_n,

           input wire i_truncated_valid,
           input wire [16 *16 -1:0] i_truncated,
           // for buffer interface
           output wire [$clog2(N) -1 :0] o_softmax_n_cnt,
           output wire [$clog2(N) -1 :0 ] o_softmax_raddr,
           input wire [16 *16 -1:0] i_softmax_rdata,

           // output interface
           output wire o_softmax_valid,
           output wire [16 *16 -1:0] o_softmax



       );

wire d_valid;
wire [26 -1 :0] d;
wire reciprocal_valid;
wire [18 -1 :0] reciprocal;
wire [4     :0] reciprocal_shift;
softmax_reciprocal #(
                       .LUT_SIZE(512)
                   ) softmax_reciprocal_inst (
                       .i_clk(i_clk),
                       .i_rst_n(i_rst_n),

                       .i_valid(d_valid),
                       .i_data(d),

                       .o_reciprocal(reciprocal),
                       .o_reciprocal_shift(reciprocal_shift),
                       .o_valid(reciprocal_valid)
                   );

softmax_core #(
                 .N(N),
                 .VL(VL)
             ) softmax_core_inst (
                 .i_clk(i_clk),
                 .i_rst_n(i_rst_n),

                 .i_truncated_valid(i_truncated_valid),
                 .i_truncated(i_truncated),
                 .o_n1_cnt(o_softmax_n_cnt),

                 .o_d_valid(d_valid),
                 .o_d(d),
                 .i_reciprocal_valid(reciprocal_valid),
                 .i_reciprocal(reciprocal),
                 .i_reciprocal_shift(reciprocal_shift),

                 .o_raddr(o_softmax_raddr),
                 .i_rdata(i_softmax_rdata),

                 .o_softmax_valid(o_softmax_valid),
                 .o_softmax(o_softmax)
             );

endmodule
