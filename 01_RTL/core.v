module core
       #(parameter M = 128,
         parameter K = 256,
         parameter N = 128,
         parameter VS_int4 = 64,     // Vector Size
         parameter VS_int8 = 32,     // Vector Size
         parameter VL = 16,     // Vector Lanes
         parameter AD = 16,     // Accumulation Depth
         parameter WIDTH_int4 = 4,
         parameter WIDTH_int8 = 8,
         parameter GLOBAL_MAX = 64,
         parameter LUT_SIZE = 512   // LUT size for reciprocal module
        )(
           input wire           i_clk,
           input wire           i_rst_n,
           input wire           i_valid,   // start signal
           input wire [1:0]     i_mode, // 00:INT4_VSQ, 01:INT4, 10:INT8

           //-------------------------------------------
           // for MAC and ACC modules
           //-------------------------------------------
           input wire [WIDTH_int4 *VL *VS_int4 -1 :0]   i_A,
           input wire [WIDTH_int4 *VS_int4 -1 :0]       i_B,
           input wire [8* VL -1 :0]                     i_A_scale,
           input wire [8 -1 :0]                         i_B_scale,
           output wire                                  o_acc_ready,
           output wire                                  o_acc_valid,   // data valid signal
           output wire                                  o_acc_last_vector,
           output wire [24 *VL *AD -1 :0]               o_acc,

           // -------------------------------------------
           // for PPU module
           // -------------------------------------------
           input wire                       i_need_scale,
           input wire                       i_need_bias,
           input wire                       i_need_relu,
           // for scale
           input wire [16 -1 :0]            i_ab_scale,
           output wire                      o_scale_valid,
           output wire [640 -1 :0]          o_scale,
           // for bias
           input wire [8 -1 :0]             i_bias,
           output wire [640 -1 :0]          o_biased,
           output wire                      o_biased_valid,
           // for truncate
           output wire [256 -1 :0]          o_truncated,
           output wire                      o_truncated_valid,
           // for vectormax
           output wire [256 -1 :0]          o_vectormax,
           output wire                      o_vectormax_valid,
           // for quantize
           output wire [8 -1 :0]            o_scale_factor,    // for int4_vsq to calculate int8 scale factor
           output wire                      o_scale_factor_valid,
           output wire [8 *16 -1 :0]        o_quantized,
           output wire                      o_quantized_valid,

           // -------------------------------------------
           // for softmax module
           // -------------------------------------------
           output wire [16 *16 -1 :0]       o_softmax,
           output wire                      o_softmax_valid
       );

// ============================================================
// Wires
// ============================================================
wire [22 *VL -1 :0] mac_out;


// ============================================================
// Instantiation
// ============================================================
mac #(.VS_int4(VS_int4),
      .VS_int8(VS_int8),
      .VL(VL),
      .WIDTH_int4(WIDTH_int4),
      .WIDTH_int8(WIDTH_int8)
     ) u_mac (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_mode(i_mode),
        .i_A(i_A),
        .i_B(i_B),
        .i_A_scale(i_A_scale),
        .i_B_scale(i_B_scale),
        .o_mac(mac_out)
    );

acc #(.K(K),
      .VS_int4(VS_int4),
      .VL(VL),
      .AD(AD)
     ) u_acc (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_valid(i_valid),
        .o_acc_ready(o_acc_ready),
        .o_acc_valid(o_acc_valid),
        .o_acc_last_vector(o_acc_last_vector),
        .i_mode(i_mode),
        .i_mac(mac_out),
        .o_acc(o_acc)
    );

//-------------------------------------------------------------
// PPU Module
//-------------------------------------------------------------
wire [6 -1 :0 ] vs_cnt_w;
wire [6 -1 :0 ] r_addr;
wire [16 *16 -1 :0] r_data;
ppu #(
        .VS_int4(VS_int4),
        .VL(VL),
        .AD(AD),
        .GLOBAL_MAX(GLOBAL_MAX),
        .LUT_SIZE(LUT_SIZE)
    ) u_ppu (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_mode(i_mode),
        .i_need_scale(i_need_scale),
        .i_need_bias(i_need_bias),
        .i_need_relu(i_need_relu),
        // for scale module
        .i_acc_last_vector(o_acc_last_vector),
        .i_acc(o_acc),
        .i_ab_scale(i_ab_scale),
        .o_scale_valid(o_scale_valid),
        .o_scale(o_scale),
        // for bias module
        .i_bias(i_bias),
        .o_biased(o_biased),
        .o_biased_valid(o_biased_valid),
        // for truncate module
        .o_truncated(o_truncated),
        .o_truncated_valid(o_truncated_valid),
        // for vectormax module
        .o_vectormax(o_vectormax),
        .o_vectormax_valid(o_vectormax_valid),
        .o_vs_cnt(vs_cnt_w),
        // for quantize module
        .o_scale_factor(o_scale_factor),
        .o_scale_factor_valid(o_scale_factor_valid),
        .o_quantized(o_quantized),
        .o_quantized_valid(o_quantized_valid),
        .o_r_addr(r_addr),
        .i_r_data(r_data)
    );

//-------------------------------------------------------------
// Buffer Module
//-------------------------------------------------------------
wire [$clog2(N) -1 :0] softmax_n_cnt;
wire [$clog2(N) -1 :0 ] softmax_raddr;
wire [16 *16 -1:0] softmax_rdata;
buffer #(
           .N(N),
           .VS_int4(VS_int4),
           .VL(VL)
       ) u_buffer (
           .i_clk(i_clk),
           .i_rst_n(i_rst_n),
           // for quantize buffer - write port
           .i_truncated_valid(o_truncated_valid),
           .i_truncated(o_truncated),
           .i_vs_cnt(vs_cnt_w),
           // for quantize buffer - read port
           .i_r_addr(r_addr),
           .o_r_data(r_data),

           // for softmax buffer - write port
           .i_softmax_n_cnt(softmax_n_cnt),
           .i_softmax_raddr(softmax_raddr),
           .o_softmax_rdata(softmax_rdata)
       );

// --------------------------------------------------------------
// softmax
// --------------------------------------------------------------
softmax #(
            .N(N),
            .VL(VL)
        ) u_softmax (
            .i_clk(i_clk),
            .i_rst_n(i_rst_n),
            .i_truncated_valid(o_truncated_valid),
            .i_truncated(o_truncated),
            // for buffer interface
            .o_softmax_n_cnt(softmax_n_cnt),
            .o_softmax_raddr(softmax_raddr),
            .i_softmax_rdata(softmax_rdata),
            // output interface
            .o_softmax_valid(o_softmax_valid),
            .o_softmax(o_softmax)
        );

endmodule
