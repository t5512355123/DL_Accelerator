module ppu #(parameter VS_int4 = 64,     // Vector Size
             parameter VL = 16,     // Vector Lanes
             parameter AD = 16,     // Accumulation Depth
             parameter GLOBAL_MAX = 64,
             parameter LUT_SIZE = 512   // LUT size for reciprocal module
            )(
           input wire i_clk,
           input wire i_rst_n,
           input wire [1:0] i_mode, // 00:INT4_VSQ, 01:INT4, 10:INT8
           input wire i_need_scale, // from controller
           input wire i_need_bias,  // from controller
           input wire i_need_relu,  // from controller

           // for scale module
           input wire                       i_acc_last_vector,
           input wire [24 *VL *AD -1 :0]    i_acc,
           input wire [16 -1 :0]            i_ab_scale,
           output wire                      o_scale_valid,
           output wire [640 -1 :0]          o_scale,

           // for bias module
           input wire [8 -1 :0]             i_bias,
           output wire [640 -1 :0]          o_biased,
           output wire                      o_biased_valid,

           // for truncate module
           output wire                      o_truncated_valid,
           output wire [256 -1 :0]          o_truncated,

           // for vectormax module
           output wire [256 -1 :0]          o_vectormax,
           output wire                      o_vectormax_valid,
           output wire [6 -1 :0 ]           o_vs_cnt,

           // for quantize
           output wire [8 -1 :0]            o_scale_factor,    // for int4_vsq to calculate int8 scale factor
           output wire                      o_scale_factor_valid,
           output wire [8* 16 -1 :0]        o_quantized,
           output wire                      o_quantized_valid,
           output wire [6 -1 :0 ]           o_r_addr,
           input wire [16 *16 -1 :0]        i_r_data
       );

// ============================================================
// Wires
// ============================================================
wire [16 -1 :0] ab_scale_w = (i_need_scale) ? i_ab_scale : 16'hFFFF; // if no scale needed, set to 1.0 in Q0.16 format;
wire [8 -1 :0] bias_w = (i_need_bias) ? i_bias : 8'h00; // if no bias needed, set to 0

scale #(.VL(VL),
        .AD(AD)
       ) u_scale (
          .i_clk(i_clk),
          .i_rst_n(i_rst_n),
          .i_acc_last_vector(i_acc_last_vector),
          .i_acc(i_acc),
          .i_ab_scale(ab_scale_w),
          .o_scale_valid(o_scale_valid),
          .o_scale(o_scale)
      );

bias #(.VL(VL)
      ) u_bias (
         .i_clk(i_clk),
         .i_rst_n(i_rst_n),
         .i_need_relu(i_need_relu),
         .i_scale(o_scale),
         .i_scale_valid(o_scale_valid),
         .i_bias(bias_w),
         .o_biased(o_biased),
         .o_biased_valid(o_biased_valid)
     );

truncate #(.VL(VL)
          ) u_truncate (
             .i_clk(i_clk),
             .i_rst_n(i_rst_n),
             .i_biased_valid(o_biased_valid),
             .i_biased(o_biased),
             .o_truncated(o_truncated),
             .o_truncated_valid(o_truncated_valid)
         );

// for reciprocal module
wire [16 -1 :0] vectormax_to_reciprocal_w;
wire vectormax_valid_to_reciprocal_w;
vectormax #(.VS_int4(VS_int4),
            .VL(VL),
            .AD(AD)
           ) u_vectormax (
              .i_clk(i_clk),
              .i_rst_n(i_rst_n),
              .i_truncated_valid(o_truncated_valid),
              .i_truncated(o_truncated),
              .o_vectormax(o_vectormax),
              .o_vectormax_valid(o_vectormax_valid),
              // for quantize buffer
              .o_vs_cnt(o_vs_cnt),
              // for reciprocal module and quantize module
              .o_vectormax_to_reciprocal(vectormax_to_reciprocal_w),
              .o_vectormax_valid_to_reciprocal(vectormax_valid_to_reciprocal_w)
          );

wire [18 -1 :0] o_reciprocal;
wire [4     :0] o_reciprocal_shift;
wire o_reciprocal_valid;
reciprocal #(
               .LUT_SIZE(LUT_SIZE)
           ) u_reciprocal (
               .i_clk(i_clk),
               .i_rst_n(i_rst_n),
               .i_data(vectormax_to_reciprocal_w),
               .i_valid(vectormax_valid_to_reciprocal_w),
               .o_reciprocal(o_reciprocal),
               .o_reciprocal_shift(o_reciprocal_shift),
               .o_valid(o_reciprocal_valid)
           );

quantize #(
             .VS_int4(VS_int4),
             .GLOBAL_MAX(GLOBAL_MAX)
         ) u_quantize (
             .i_clk(i_clk),
             .i_rst_n(i_rst_n),
             .i_mode(i_mode),

             // communicate with vector max module
             .i_vectormax_valid(vectormax_valid_to_reciprocal_w),
             .i_vectormax(vectormax_to_reciprocal_w),

             // communicate with reciprocal module
             .i_reciprocal_valid(o_reciprocal_valid),
             .i_reciprocal(o_reciprocal),
             .i_reciprocal_shift(o_reciprocal_shift),

             // communicate with buffer
             .o_r_addr(o_r_addr),
             .i_r_data(i_r_data),

             // communicate with  ppu
             .o_scale_factor_valid(o_scale_factor_valid),
             .o_scale_factor(o_scale_factor),
             .o_quantized_valid(o_quantized_valid),
             .o_quantized(o_quantized)
         );


endmodule
