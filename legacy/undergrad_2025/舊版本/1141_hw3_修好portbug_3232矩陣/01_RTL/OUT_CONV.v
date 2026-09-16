module OUT_CONV #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64,   // Cols of B, cols of C
           parameter VL       = 16,
           parameter AD      = 16,
           parameter word_len = 8,    // Bit-width of each element
           parameter out_len  = 40    // Bit-width of each output element
       )(
           input clk,
           input rst,
           input [1:0] mode, // 00: INT8, 01: INT4, 10: INT4_VSQ

           input [40 *AD -1 :0] C_partial_1D, //640 bit
           input done_partial,
           input [4:0] cnt,


           output reg [40 *M *N -1 :0] C_out_1D,
           output reg done
       );

parameter VS_int8 = 32;
parameter VS_int4 = 64;

parameter INT8 = 2'b00;
parameter INT4 = 2'b01;
parameter INT4_VSQ = 2'b10;

reg done_delay;
reg [8:0] n0,m0;

wire [6:0] VS = (mode==INT8)? VS_int8 : VS_int4;

reg [40-1:0] C_partial [0:AD-1];
reg [40-1:0] C_out [0:M-1][0:N-1];


// C_out 2D array to 1D array
genvar ci, cj;
generate
    for (ci = 0; ci < M; ci = ci + 1)
    begin : gen_ci
        for (cj = 0; cj < N; cj = cj + 1)
        begin : gen_cj
            always @(*)
            begin
                C_out_1D[(ci*N + cj + 1)*40-1 -: 40] = C_out[ci][cj];
            end
        end
    end
endgenerate

// C_partial to 2D
integer idx;
always @(*)
begin
    for (idx = 0; idx < AD; idx = idx + 1)
    begin
        C_partial[idx] = C_partial_1D[(idx+1)*40-1 -: 40];
    end
end

// 累加
integer i, j;
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        done <= 0;
        done_delay <= 0;
        n0 <= 0;
        m0 <= 0;

        // 初始化C矩陣
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N; j = j + 1)
            begin
                C_out[i][j] <= 0;
            end
        end
    end
    else
    begin
        // 計數
        if (done_partial && cnt == 1)
        begin
            n0 <= (n0==N-AD) ? 0 : n0 + AD;
            if (n0 == N-AD)
            begin
                m0 <= (m0==M-VL) ? 0 : m0 + VL;
            end
        end
        // 把部分結果寫入C矩陣
        if (done_partial)
        begin
            for (i = 0; i < VL; i = i + 1)
            begin
                C_out[m0+16-cnt][n0+i] <= C_partial[i];
            end
        end

        if (m0 == M-VL && n0 == N-AD && done_partial && cnt == 1)
            done <= 1;
    end

end

endmodule
