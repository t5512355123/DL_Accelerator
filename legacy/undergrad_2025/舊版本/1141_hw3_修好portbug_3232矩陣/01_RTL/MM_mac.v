module MM_mac #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64,   // Cols of B, cols of C
           parameter VL       = 16,
           parameter AD      = 16,
           parameter word_len = 8,    // Bit-width of each element
           parameter out_len  = 24    // Bit-width of each output element
       )(
           input wire clk,
           input wire rst,
           input wire [1:0] mode, // 00: INT8, 01: INT4, 10: INT4_VSQ

           // BUFFER輸入
           input wire [264-1:0] A_sub_1, A_sub_2, A_sub_3, A_sub_4, A_sub_5, A_sub_6, A_sub_7, A_sub_8, A_sub_9, A_sub_10, A_sub_11, A_sub_12, A_sub_13, A_sub_14, A_sub_15, A_sub_16,
           input wire [264-1:0] B_vec,

           //迴圈變數
           input wire [8:0] m0, n0, k0, ad0,

           // ACC
           input wire [out_len *VL *AD -1 :0] Collector_1D,
           output reg [out_len *VL *AD -1 :0] Collector_w_1D
       );
//參數設定

// parameter VS = (word_len == 8)? 32 : 64; // vector size
parameter VS_int8 = 32;
parameter VS_int4 = 64;

parameter INT8 = 2'b00;
parameter INT4 = 2'b01;
parameter INT4_VSQ = 2'b10;

wire [6:0] VS = (mode==INT8)? VS_int8 : VS_int4;

// Saturation
function signed [23:0] saturating_add_24bit;
    input signed [21:0] a;  // 22-bit signed
    input signed [23:0] b;  // 24-bit signed
    reg   signed [24:0] sum; // 暫存比 24-bit 大一點，避免溢位
    begin
        sum = a + b;

        // 定義 24-bit signed 的上下限
        if (sum > 24'sb011111111111111111111111)
        begin
            saturating_add_24bit = 24'sb011111111111111111111111;  // 最大值 =  2^23 - 1
        end
        else if (sum < 24'sb100000000000000000000000)
        begin
            saturating_add_24bit = 24'sb100000000000000000000000; // 最小值 = -2^23
        end
        else
        begin
            saturating_add_24bit = sum[23:0];     // 在範圍內，直接取 24-bit
        end
    end
endfunction
// Rounding
function [7:0] round16_to_8bit;
    input [15:0] a;  // 22-bit signed
    reg   [8:0] a_9bit; // 暫存比 24-bit 大一點，避免溢位
    begin
        a_9bit = a >> 7; // Divide by 128
        round16_to_8bit = (a_9bit[0])? (a_9bit[8:1] + 1) : a_9bit[8:1];
    end
endfunction



///////////////////////////////////////////////MAC單元////////////////////////////////////////////////

// 16個lane，一共有32 wide的乘法結果
wire [16-1 :0] partial_sum_INT8_1 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_2 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_3 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_4 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_5 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_6 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_7 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_8 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_9 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_10 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_11 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_12 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_13 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_14 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_15 [0:VS_int8-1];
wire [16-1 :0] partial_sum_INT8_16 [0:VS_int8-1];

// 16個lane，一共有64 wide的乘法結果
wire [8-1 :0] partial_sum_INT4_1 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_2 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_3 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_4 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_5 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_6 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_7 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_8 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_9 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_10 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_11 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_12 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_13 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_14 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_15 [0:VS_int4-1];
wire [8-1 :0] partial_sum_INT4_16 [0:VS_int4-1];


generate
    genvar gd,ge,gf;
    for (gd = 0; gd < VS_int8; gd = gd + 1)
    begin
        assign partial_sum_INT8_1[gd]  = A_sub_1[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_2[gd]  = A_sub_2[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_3[gd]  = A_sub_3[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_4[gd]  = A_sub_4[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_5[gd]  = A_sub_5[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_6[gd]  = A_sub_6[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_7[gd]  = A_sub_7[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_8[gd]  = A_sub_8[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_9[gd]  = A_sub_9[(264-1)-gd*8 -: 8]  * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_10[gd] = A_sub_10[(264-1)-gd*8 -: 8] * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_11[gd] = A_sub_11[(264-1)-gd*8 -: 8] * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_12[gd] = A_sub_12[(264-1)-gd*8 -: 8] * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_13[gd] = A_sub_13[(264-1)-gd*8 -: 8] * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_14[gd] = A_sub_14[(264-1)-gd*8 -: 8] * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_15[gd] = A_sub_15[(264-1)-gd*8 -: 8] * B_vec[(264-1)-gd*8 -: 8];
        assign partial_sum_INT8_16[gd] = A_sub_16[(264-1)-gd*8 -: 8] * B_vec[(264-1)-gd*8 -: 8];
    end

    for (gd = 0; gd < VS_int4; gd = gd + 1)
    begin
        assign partial_sum_INT4_1[gd] = A_sub_1[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_2[gd] = A_sub_2[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_3[gd] = A_sub_3[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_4[gd] = A_sub_4[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_5[gd] = A_sub_5[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_6[gd] = A_sub_6[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_7[gd] = A_sub_7[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_8[gd] = A_sub_8[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_9[gd] = A_sub_9[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_10[gd] = A_sub_10[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_11[gd] = A_sub_11[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_12[gd] = A_sub_12[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_13[gd] = A_sub_13[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_14[gd] = A_sub_14[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_15[gd] = A_sub_15[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
        assign partial_sum_INT4_16[gd] = A_sub_16[(264-1)-gd*4 -: 4] * B_vec[(264-1)-gd*4 -: 4];
    end
endgenerate
// VSQ乘法
wire [15:0] VSQ_16bit [0:VL-1];
assign VSQ_16bit[0] = A_sub_1[7:0] * B_vec[7:0];
assign VSQ_16bit[1] = A_sub_2[7:0] * B_vec[7:0];
assign VSQ_16bit[2] = A_sub_3[7:0] * B_vec[7:0];
assign VSQ_16bit[3] = A_sub_4[7:0] * B_vec[7:0];
assign VSQ_16bit[4] = A_sub_5[7:0] * B_vec[7:0];
assign VSQ_16bit[5] = A_sub_6[7:0] * B_vec[7:0];
assign VSQ_16bit[6] = A_sub_7[7:0] * B_vec[7:0];
assign VSQ_16bit[7] = A_sub_8[7:0] * B_vec[7:0];
assign VSQ_16bit[8] = A_sub_9[7:0] * B_vec[7:0];
assign VSQ_16bit[9] = A_sub_10[7:0] * B_vec[7:0];
assign VSQ_16bit[10] = A_sub_11[7:0] * B_vec[7:0];
assign VSQ_16bit[11] = A_sub_12[7:0] * B_vec[7:0];
assign VSQ_16bit[12] = A_sub_13[7:0] * B_vec[7:0];
assign VSQ_16bit[13] = A_sub_14[7:0] * B_vec[7:0];
assign VSQ_16bit[14] = A_sub_15[7:0] * B_vec[7:0];
assign VSQ_16bit[15] = A_sub_16[7:0] * B_vec[7:0];

integer i, j;

reg [21-1:0] mult_out_INT8 [0:VL-1];
reg [14-1:0] mult_out_INT4 [0:VL-1];
reg [22-1:0] mult_out_INT4_VSQ [0:VL-1];
always @(*)
begin
    // defult
    for (i = 0; i < VL; i = i + 1)
    begin
        mult_out_INT8[i] = 0;
        mult_out_INT4[i] = 0;
        mult_out_INT4_VSQ[i] = 0;
    end
    // 累加partial sum，得出該lane的乘法結果
    for (i = 0; i < VS_int8; i = i + 1)
    begin
        mult_out_INT8[0] = mult_out_INT8[0] + partial_sum_INT8_1[i];
        mult_out_INT8[1] = mult_out_INT8[1] + partial_sum_INT8_2[i];
        mult_out_INT8[2] = mult_out_INT8[2] + partial_sum_INT8_3[i];
        mult_out_INT8[3] = mult_out_INT8[3] + partial_sum_INT8_4[i];
        mult_out_INT8[4] = mult_out_INT8[4] + partial_sum_INT8_5[i];
        mult_out_INT8[5] = mult_out_INT8[5] + partial_sum_INT8_6[i];
        mult_out_INT8[6] = mult_out_INT8[6] + partial_sum_INT8_7[i];
        mult_out_INT8[7] = mult_out_INT8[7] + partial_sum_INT8_8[i];
        mult_out_INT8[8] = mult_out_INT8[8] + partial_sum_INT8_9[i];
        mult_out_INT8[9] = mult_out_INT8[9] + partial_sum_INT8_10[i];
        mult_out_INT8[10] = mult_out_INT8[10] + partial_sum_INT8_11[i];
        mult_out_INT8[11] = mult_out_INT8[11] + partial_sum_INT8_12[i];
        mult_out_INT8[12] = mult_out_INT8[12] + partial_sum_INT8_13[i];
        mult_out_INT8[13] = mult_out_INT8[13] + partial_sum_INT8_14[i];
        mult_out_INT8[14] = mult_out_INT8[14] + partial_sum_INT8_15[i];
        mult_out_INT8[15] = mult_out_INT8[15] + partial_sum_INT8_16[i];
    end
    for (i = 0; i < VS_int4; i = i + 1)
    begin
        mult_out_INT4[0] = mult_out_INT4[0] + partial_sum_INT4_1[i];
        mult_out_INT4[1] = mult_out_INT4[1] + partial_sum_INT4_2[i];
        mult_out_INT4[2] = mult_out_INT4[2] + partial_sum_INT4_3[i];
        mult_out_INT4[3] = mult_out_INT4[3] + partial_sum_INT4_4[i];
        mult_out_INT4[4] = mult_out_INT4[4] + partial_sum_INT4_5[i];
        mult_out_INT4[5] = mult_out_INT4[5] + partial_sum_INT4_6[i];
        mult_out_INT4[6] = mult_out_INT4[6] + partial_sum_INT4_7[i];
        mult_out_INT4[7] = mult_out_INT4[7] + partial_sum_INT4_8[i];
        mult_out_INT4[8] = mult_out_INT4[8] + partial_sum_INT4_9[i];
        mult_out_INT4[9] = mult_out_INT4[9] + partial_sum_INT4_10[i];
        mult_out_INT4[10] = mult_out_INT4[10] + partial_sum_INT4_11[i];
        mult_out_INT4[11] = mult_out_INT4[11] + partial_sum_INT4_12[i];
        mult_out_INT4[12] = mult_out_INT4[12] + partial_sum_INT4_13[i];
        mult_out_INT4[13] = mult_out_INT4[13] + partial_sum_INT4_14[i];
        mult_out_INT4[14] = mult_out_INT4[14] + partial_sum_INT4_15[i];
        mult_out_INT4[15] = mult_out_INT4[15] + partial_sum_INT4_16[i];
    end
    // VSQ 和 INT4相乘
    for (i = 0; i < VL; i = i + 1)
    begin
        mult_out_INT4_VSQ[i] = (mode==INT4_VSQ)? mult_out_INT4[i] * round16_to_8bit(VSQ_16bit[i]): 0;
    end
end

//創建collector矩陣
reg [out_len-1:0] Collector [0:VL-1][0:AD-1];
// 將1D Collector_1D 轉回2D Collector
genvar vi, vj;
generate
    for (vi = 0; vi < VL; vi = vi + 1)
    begin : gen_vi
        for (vj = 0; vj < AD; vj = vj + 1)
        begin : gen_vj
            always @(*)
            begin
                Collector[vi][vj] = Collector_1D[(vi*AD + vj + 1)*out_len-1 -: out_len];
            end
        end
    end
endgenerate

reg [out_len-1:0] Collector_w [0:VL-1][0:AD-1];
always @(*)
begin
    // defult
    for (i = 0; i < VL; i = i + 1)
    begin
        for (j = 0; j < AD; j = j + 1)
        begin
            Collector_w[i][j] = Collector[i][j];
        end
    end

    case (mode)
        INT8:
        begin
            for (i = 0; i < VL; i = i + 1)
            begin
                Collector_w[i][ad0] = Collector[i][ad0] + mult_out_INT8[i];
            end
        end
        INT4:
        begin
            for (i = 0; i < VL; i = i + 1)
            begin
                Collector_w[i][ad0] = Collector[i][ad0] + mult_out_INT4[i];
            end
        end
        INT4_VSQ:
        begin
            for (i = 0; i < VL; i = i + 1)
            begin
                Collector_w[i][ad0] = Collector[i][ad0] + mult_out_INT4_VSQ[i];
            end
        end
        default:
            ;
    endcase

    // 將2D Collector_w轉成1D輸出
    for (i = 0; i < VL; i = i + 1)
    begin
        for (j= 0; j < AD; j = j + 1)
        begin
            Collector_w_1D[(i*AD + j + 1)*out_len-1 -: out_len] = Collector_w[i][j];
        end
    end
end


///////////////////////////////////////////////MAC單元////////////////////////////////////////////////
endmodule
