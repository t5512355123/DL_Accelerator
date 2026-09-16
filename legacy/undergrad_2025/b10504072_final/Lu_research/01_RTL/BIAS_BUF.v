module BIAS_BUF #(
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
           input [4:0] cnt_bias, //表示有輸出
           input [16*M*N -1:0] M_bias_in,
           input done_bias,

           output reg [16*16-1:0] bias_1D //16個bias 每個16 bit
       );

reg [8:0] n0, m0; //計算已經幾次了
reg [16-1:0] M_bias_2D [0:M-1][0:N-1];


integer i, j;
always @(*)
begin
    // 轉換M_bias_in to 2D array
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            M_bias_2D[i][j] = M_bias_in[(i*N + j + 1)*16-1 -: 16];

    // 輸出bias_1D
    bias_1D = 0;
    if (done_bias)
        for (j = 0; j < AD; j = j + 1)
            bias_1D[(j+1)*16-1 -: 16] = M_bias_2D[m0+16-cnt_bias][n0 + j];
end

//計算座標
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        n0 <= 0;
        m0 <= 0;
    end
    else
    begin
        if (done_bias && cnt_bias == 1)
        begin
            n0 <= (n0==N-AD) ? 0 : n0 + AD;
            if (n0 == N-AD)
            begin
                m0 <= (m0==M-VL) ? 0 : m0 + VL;
            end
        end
    end
end
endmodule
