module OUT_CONV #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64,   // Cols of B, cols of C
           parameter VL       = 16,
           parameter AD      = 16,
           parameter word_len  = 40    // Bit-width of each output element
       )(
           input clk,
           input rst,
           input [1:0] mode, // 00: INT8, 01: INT4, 10: INT4_VSQ

           input [word_len *AD -1 :0] C_partial_1D, //640 bit
           input done_partial,
           input [4:0] cnt,

           output reg [word_len *M *N -1 :0] C_out_1D,
           output reg done,

           //輸出給Quan 或是 softmax
           input en,
           output reg o_valid,
           output [word_len *N-1:0] row_data
       );

parameter VS_int8 = 32;
parameter VS_int4 = 64;

parameter INT8 = 2'b00;
parameter INT4 = 2'b01;
parameter INT4_VSQ = 2'b10;

reg done_delay;
reg [8:0] n0,m0;


reg [word_len-1:0] C_partial [0:AD-1];
reg [word_len-1:0] C_out [0:M-1][0:N-1];

reg [word_len *N-1:0] row_data_w, row_data_r;
assign row_data = row_data_r;
// C_out 2D array to 1D array
genvar ci, cj;
generate
    for (ci = 0; ci < M; ci = ci + 1)
    begin : gen_ci
        for (cj = 0; cj < N; cj = cj + 1)
        begin : gen_cj
            always @(*)
            begin
                C_out_1D[(ci*N + cj + 1)*word_len-1 -: word_len] = C_out[ci][cj];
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
        C_partial[idx] = C_partial_1D[(idx+1)*word_len-1 -: word_len];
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
        row_data_r <= 0;
        o_valid <= 0;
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
        if (done == 0)
        begin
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
            begin
                done <= 1;
                n0 <= 0;
                m0 <= 0;
            end
        end
        else
        begin
            o_valid <= 0;
            if (en && (o_valid == 0))
            begin
                m0 <= m0 + 1;
                row_data_r <= C_out_1D[(m0*N*word_len) +: (word_len*N)];
                o_valid <= 1;
            end
        end
    end


end

endmodule
