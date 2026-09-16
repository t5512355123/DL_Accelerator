module SCALE_BUF #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64,   // Cols of B, cols of C
           parameter VL       = 16,
           parameter AD      = 16,
           parameter word_len = 8,    // Bit-width of each element
           parameter out_len  = 24    // Bit-width of each output element
       )(
           input clk,
           input rst,

           input [16*M*N -1:0] M_scale_in, // M_scale for each M
           input [4:0] cnt_scale, //表示scale成功
           input done_scale, //表示scale成功

           output reg [16*16-1:0] M_scale // M_scale for each AD
       );

reg [8:0] n0, m0; //計算已經幾次了
reg [16-1:0] M_scale_2D [0:M-1][0:N-1];
integer i, j;

//輸出
always @(*)
begin
    M_scale = 0;
    // M_scale 1D array to 2D array
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            M_scale_2D[i][j] = M_scale_in[(i*N + j + 1)*16-1 -: 16];

    if (done_scale)
    begin
        for (j = 0; j < AD; j = j + 1)
        begin
            M_scale[(j+1)*16-1 -: 16] = M_scale_2D[m0+16-cnt_scale][n0 + j];
        end
    end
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
        if (done_scale && cnt_scale == 1)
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
