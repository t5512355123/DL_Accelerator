module core #(parameter M        = 32,   // Rows of A, rows of C
              parameter K        = 64,  // Cols of A, rows of B
              parameter N        = 32,   // Cols of B, cols of C
              parameter VL       = 16,
              parameter AD      = 16,
              parameter word_len = 8,    // Bit-width of each element
              parameter out_len  = 24   // Bit-width of each output element
             )(
           input i_clk,
           input rst,
           input wire [264-1:0] A_sub_1, A_sub_2, A_sub_3, A_sub_4, A_sub_5, A_sub_6, A_sub_7, A_sub_8, A_sub_9, A_sub_10, A_sub_11, A_sub_12, A_sub_13, A_sub_14, A_sub_15, A_sub_16,
           input wire [264-1:0] B_vec,
           input [16*16-1:0] M_scale_int8,
           input [16*16-1:0] M_bias_int8,
           input [8*M*N-1 : 0] C_golden_QUAN_int8,

           output [8:0] m0, n0, k0, ad0,
           output [4:0] cnt_scale_int8, cnt_bias_int8,
           output done_scale_int8, done_bias_int8,

           output done_int8,
           output [40*M*N-1 : 0] C_out_int8_ReLU,
           output [M*N*16-1 :0] o_trunc,
           output [M*N*8-1 :0] o_quan,
           output [M*16-1 :0] o_1D_scale, o_1D_row_min,
           output o_quan_valid,

           output [8*M*N-1 : 0] C_out_int8_softmax,
           output  done_softmax_int8
       );


wire clk;
assign clk = i_clk;
//--------------------------------------連線-------------------------------------//
wire [24*64*64-1 : 0] C_out_int8;
wire [40*64*64-1 : 0] C_out_int8_scale, C_out_int8_bias;
// wire [8*64*64-1 : 0] C_out_int8_softmax;
wire [640 -1 : 0] C_partial_int8_scale, C_partial_int8_bias;
// wire [16*16-1:0] M_scale_int8, M_bias_int8;
// wire [4:0] cnt_scale_int8, cnt_bias_int8;
// wire done_int8;
// wire done_softmax_int8;
wire done_partial_int8;
// wire done_scale_int8, done_bias_int8;

wire [264-1:0] A_sub_1_int8, A_sub_2_int8, A_sub_3_int8, A_sub_4_int8, A_sub_5_int8, A_sub_6_int8, A_sub_7_int8, A_sub_8_int8, A_sub_9_int8, A_sub_10_int8, A_sub_11_int8, A_sub_12_int8, A_sub_13_int8, A_sub_14_int8, A_sub_15_int8, A_sub_16_int8;
wire [264-1:0] B_vec_int8;
wire [8:0] m0_int8, n0_int8, k0_int8, ad0_int8;

wire [out_len *VL *AD -1 :0] Collector_1D_int8;
wire [out_len *VL *AD -1 :0] Collector_w_1D_int8;
wire [out_len *VL *AD -1 :0] C_partial_1D_int8;

// wire [M*N*16-1 :0] o_trunc;
wire o_trunc_valid;

// wire [M*N*8-1 :0] o_quan;
// wire [M*N*16-1 :0] o_1D_scale, o_1D_row_min;
// wire o_quan_valid;

wire done_counter;

//---輸出
assign m0 = m0_int8;
assign n0 = n0_int8;
assign k0 = k0_int8;
assign ad0 = ad0_int8;



//-----------------------------------------MM_mac-----------------------------------------//
MM_mac MM_int8(
           .clk(clk),
           .rst(rst),
           .mode(2'b00), // 0: INT8 1: INT4
           .A_sub_1(A_sub_1), .A_sub_2(A_sub_2), .A_sub_3(A_sub_3), .A_sub_4(A_sub_4), .A_sub_5(A_sub_5), .A_sub_6(A_sub_6), .A_sub_7(A_sub_7), .A_sub_8(A_sub_8),
           .A_sub_9(A_sub_9), .A_sub_10(A_sub_10), .A_sub_11(A_sub_11), .A_sub_12(A_sub_12), .A_sub_13(A_sub_13), .A_sub_14(A_sub_14), .A_sub_15(A_sub_15), .A_sub_16(A_sub_16),
           .B_vec(B_vec),

           .m0(m0_int8), .n0(n0_int8), .k0(k0_int8), .ad0(ad0_int8),

           .Collector_1D(Collector_1D_int8),
           .Collector_w_1D(Collector_w_1D_int8)
       );
//-----------------------------------------MM_mac-----------------------------------------//

//-----------------------------------------COUNTER-----------------------------------------//
COUNTER#(.M       ( M),
         .K       ( K),
         .N       ( N)) counter_int8(
           .clk(clk),
           .rst(rst),
           .mode(2'b00), // 0: INT8 1: INT4
           .m0(m0_int8), .n0(n0_int8), .k0(k0_int8), .ad0(ad0_int8),
           .done_counter(done_counter)
       );
//-----------------------------------------COUNTER-----------------------------------------//

//-----------------------------------------ACC-----------------------------------------//
ACC#(.M       ( M),
     .K       ( K),
     .N       ( N)) acc_int8(
       .clk(clk),
       .rst(rst),
       .mode(2'b00), // 0: INT8 1: INT4
       .m0(m0_int8), .n0(n0_int8), .k0(k0_int8), .ad0(ad0_int8),
       .Collector_w_1D(Collector_w_1D_int8),
       .done_counter(done_counter),
       .Collector_1D(Collector_1D_int8),
       .done_partial(done_partial_int8),
       .C_partial_1D(C_partial_1D_int8)
   );

//----------------------------------------PER_M_SCALE-----------------------------------------//
PER_M_SCALE#() per_m_scale_int8(
               .clk(clk),
               .rst(rst),
               .M_scale(M_scale_int8),
               .C_partial_1D(C_partial_1D_int8),
               .done_partial(done_partial_int8),
               .cnt_scale(cnt_scale_int8),
               .C_scaled_1D(C_partial_int8_scale),
               .done_scale(done_scale_int8)
           );

//--------------------------------------BIAS-----------------------------------------//
BIAS#() bias_int8(
        .clk(clk),
        .rst(rst),
        .done_scale(done_scale_int8),
        .C_scaled_1D(C_partial_int8_scale),
        .bias_1D(M_bias_int8),
        .C_bias_1D(C_partial_int8_bias),
        .cnt_bias(cnt_bias_int8),
        .done_bias(done_bias_int8)
    );

//-----------------------------------------OUT_CONV-----------------------------------------//
OUT_CONV#(.M       ( M),
          .K       ( K),
          .N       ( N)) out_conv_int8(
            .clk(clk),
            .rst(rst),
            .mode(2'b00), // 0: INT8 1: INT4
            .C_partial_1D(C_partial_int8_bias),
            .done_partial(done_bias_int8),
            .cnt(cnt_bias_int8),
            .C_out_1D(C_out_int8_ReLU),
            .done(done_int8)
        );
//----------------------------------------TRUNCATE-----------------------------------------//
TRUNC #(
          .M(M),
          .N(N),
          .I_LEN(40),
          .O_LEN(16),
          .CHUNK(2)
      ) TRUNC_inst (
          .i_1D(C_out_int8_ReLU),
          .i_valid(done_int8),
          .o_1D(o_trunc),
          .o_valid(o_trunc_valid)
      );
//--------Quantize--------//
QUAN #(
         .M(M),
         .N(N),
         .I_LEN(16),
         .O_LEN(8),
         .CHUNK(2)
     ) QUAN_inst (
         .clk(clk),
         .rst(rst),
         .i_1D(o_trunc),
         .i_valid(o_trunc_valid),
         .o_1D(o_quan),
         .o_valid(o_quan_valid),
         .o_1D_scale(o_1D_scale),
         .o_1D_row_min(o_1D_row_min)
     );

//-----------------------------------------SOFTMAX-----------------------------------------//
SOFTMAX#(
           .M(M),
           .N(N),
           .I_LEN(8),
           .O_LEN(8),
           .CHUNK(16)
       ) softmax_int8(
           .clk(clk),
           .rst(rst),
           //    .i_1D(o_quan),
           .i_1D(C_golden_QUAN_int8),
           .i_valid(o_quan_valid),
           .o_1D(C_out_int8_softmax),
           .o_valid(done_softmax_int8)
       );

endmodule
