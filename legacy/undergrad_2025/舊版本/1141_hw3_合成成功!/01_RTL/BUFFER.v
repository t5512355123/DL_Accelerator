module BUFFER #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64,   // Cols of B, cols of C
           parameter word_len = 8    // Bit-width of each element
       )(
           input wire [8:0] m0, n0, k0, ad0,

           input wire [word_len *M *K -1 : 0] A_in,
           input wire [word_len *K *N -1 : 0] B_in,
           input wire [8*M*K/64-1:0] A_VSQ, // 16 Lanes for A
           input wire [8*K/64*N-1:0] B_VSQ,

           // 16 Lanes for A
           output wire [264-1:0] A_sub_1, A_sub_2, A_sub_3, A_sub_4, A_sub_5, A_sub_6, A_sub_7, A_sub_8, A_sub_9, A_sub_10, A_sub_11, A_sub_12, A_sub_13, A_sub_14, A_sub_15, A_sub_16,
           output wire [264-1:0] B_vec
       );

parameter VS = (word_len == 8) ? 32 : 64; // Vector Size

//-------------------------------------------------轉回巨型矩陣-------------------------------------------------//
// 轉回A矩陣
wire [word_len-1:0] A [0:M-1][0:K-1];
genvar gi, gj;
generate
    for (gi = 0; gi < M; gi = gi + 1)
    begin : gen_A_row
        for (gj = 0; gj < K; gj = gj + 1)
        begin : gen_A_col
            assign A[gi][gj] = A_in[(gi*K+gj+1)*word_len-1 -: word_len];
        end
    end
endgenerate
// 轉回B矩陣
wire [word_len-1:0] B [0:K-1][0:N-1];
generate
    genvar gk, gl;
    for (gk = 0; gk < K; gk = gk + 1)
    begin : gen_B_row
        for (gl = 0; gl < N; gl = gl + 1)
        begin : gen_B_col
            assign B[gk][gl] = B_in[(gk*N+gl+1)*word_len-1 -: word_len];
        end
    end
endgenerate
// 轉回A_VSQ矩陣
wire [8-1:0] A_VSQ_mat [0:M-1][0:K/VS-1];
generate
    for (gi = 0; gi < M; gi = gi + 1)
    begin : gen_A_vsq_row
        for (gj = 0; gj < K/VS; gj = gj + 1)
        begin : gen_A_vsq_col
            assign A_VSQ_mat[gi][gj] = A_VSQ[(gi*K/VS+gj+1)*8-1 -: 8];
        end
    end
endgenerate
// 轉回B_VSQ矩陣
wire [8-1:0] B_VSQ_mat [0:K/VS-1][0:N-1];
generate
    for (gi = 0; gi < K/VS; gi = gi + 1)
    begin : gen_B_vsq_row
        for (gj = 0; gj < N; gj = gj + 1)
        begin : gen_B_vsq_col
            assign B_VSQ_mat[gi][gj] = B_VSQ[(gi*N+gj+1)*8-1 -: 8];
        end
    end
endgenerate
//-------------------------------------------------轉回巨型矩陣-------------------------------------------------//

//-----------------------------------------------模擬深度=1的Buffer----------------------------------------//
//計算小矩陣
generate
    genvar gc;
    for (gc = 0; gc < VS; gc = gc + 1)
    begin
        // [8bit 8bit 8bit ...] 264bit
        assign A_sub_1[(264-1)-gc*word_len -: word_len] = A[m0][k0+gc];
        assign A_sub_2[(264-1)-gc*word_len -: word_len] = A[m0+1][k0+gc];
        assign A_sub_3[(264-1)-gc*word_len -: word_len] = A[m0+2][k0+gc];
        assign A_sub_4[(264-1)-gc*word_len -: word_len] = A[m0+3][k0+gc];
        assign A_sub_5[(264-1)-gc*word_len -: word_len] = A[m0+4][k0+gc];
        assign A_sub_6[(264-1)-gc*word_len -: word_len] = A[m0+5][k0+gc];
        assign A_sub_7[(264-1)-gc*word_len -: word_len] = A[m0+6][k0+gc];
        assign A_sub_8[(264-1)-gc*word_len -: word_len] = A[m0+7][k0+gc];
        assign A_sub_9[(264-1)-gc*word_len -: word_len] = A[m0+8][k0+gc];
        assign A_sub_10[(264-1)-gc*word_len -: word_len] = A[m0+9][k0+gc];
        assign A_sub_11[(264-1)-gc*word_len -: word_len] = A[m0+10][k0+gc];
        assign A_sub_12[(264-1)-gc*word_len -: word_len] = A[m0+11][k0+gc];
        assign A_sub_13[(264-1)-gc*word_len -: word_len] = A[m0+12][k0+gc];
        assign A_sub_14[(264-1)-gc*word_len -: word_len] = A[m0+13][k0+gc];
        assign A_sub_15[(264-1)-gc*word_len -: word_len] = A[m0+14][k0+gc];
        assign A_sub_16[(264-1)-gc*word_len -: word_len] = A[m0+15][k0+gc];

        // [8bit] VSQ
        assign A_sub_1 [7:0] = A_VSQ_mat[m0][k0/VS];
        assign A_sub_2 [7:0] = A_VSQ_mat[m0+1][k0/VS];
        assign A_sub_3 [7:0] = A_VSQ_mat[m0+2][k0/VS];
        assign A_sub_4 [7:0] = A_VSQ_mat[m0+3][k0/VS];
        assign A_sub_5 [7:0] = A_VSQ_mat[m0+4][k0/VS];
        assign A_sub_6 [7:0] = A_VSQ_mat[m0+5][k0/VS];
        assign A_sub_7 [7:0] = A_VSQ_mat[m0+6][k0/VS];
        assign A_sub_8 [7:0] = A_VSQ_mat[m0+7][k0/VS];
        assign A_sub_9 [7:0] = A_VSQ_mat[m0+8][k0/VS];
        assign A_sub_10[7:0] = A_VSQ_mat[m0+9][k0/VS];
        assign A_sub_11[7:0] = A_VSQ_mat[m0+10][k0/VS];
        assign A_sub_12[7:0] = A_VSQ_mat[m0+11][k0/VS];
        assign A_sub_13[7:0] = A_VSQ_mat[m0+12][k0/VS];
        assign A_sub_14[7:0] = A_VSQ_mat[m0+13][k0/VS];
        assign A_sub_15[7:0] = A_VSQ_mat[m0+14][k0/VS];
        assign A_sub_16[7:0] = A_VSQ_mat[m0+15][k0/VS];
    end
endgenerate
//計算小向量
generate
    genvar ga;
    for (ga = 0; ga < VS; ga = ga + 1)
    begin
        // [8bit 8bit 8bit ...] 264bit
        assign B_vec[(264-1)-ga*word_len -: word_len] = B[ga+k0][n0+ad0];
        // [8bit] VSQ
        assign B_vec [7:0] = B_VSQ_mat[k0/VS][n0+ad0];
    end
endgenerate
//-----------------------------------------------模擬深度=1的Buffer----------------------------------------//

endmodule
