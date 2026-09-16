module SOFTMAX #(
           parameter M           = 4,
           parameter N           = 4,
           parameter I_LEN      = 8,
           parameter O_LEN     = 8
       )(
           input clk,
           input rst,
           input [M*N*I_LEN-1:0] i_1D,
           input i_valid,

           output reg [M*N*O_LEN-1:0] o_1D,
           output reg o_valid
       );

reg [I_LEN-1:0] row_max [0: M-1]; // 每一row的最大值
reg [I_LEN-1:0] i_2D [0: M-1][0: N-1];
reg [O_LEN-1:0] exp_2D [0: M-1][0: N-1];
reg [O_LEN-1:0] sum_exp [0: M-1]; // 擴展位寬以防溢位
reg [O_LEN-1:0] diff;
reg [O_LEN-1:0] o_2D [0: M-1][0: N-1];
integer i, j;
always @(*)
begin
    //--------------------------------------------------
    // Step 0: Reshape 1D input to 2D array
    //--------------------------------------------------
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            i_2D[i][j] = i_1D[(i*N + j +1)*I_LEN -1 -: I_LEN];

    //--------------------------------------------------
    // Step 1: Find the max value in each row
    //--------------------------------------------------
    for (i = 0; i < M; i = i + 1)
    begin
        row_max[i] = i_2D[i][0]; // 初始化為該row的第一個元素
        for (j = 1; j < N; j = j + 1)
        begin
            if (i_2D[i][j] > row_max[i])
                row_max[i] = i_2D[i][j];
        end
    end

    //--------------------------------------------------
    // Step 2: Subtract max from each element and compute exponentials, sum per row
    //--------------------------------------------------
    for (i = 0; i < M; i = i + 1)
    begin
        for (j = 0; j < N; j = j + 1)
        begin
            diff = row_max[i] - i_2D[i][j];
            // 位移
            exp_2D[i][j] = (diff > 7) ? 8'b0 : (8'b1000_0000 >> diff);
        end
    end

    for (i = 0; i < M; i = i + 1)
    begin
        sum_exp[i] = 0;
        for (j = 0; j < N; j = j + 1)
        begin
            sum_exp[i] = sum_exp[i] + exp_2D[i][j];
        end
    end

    //--------------------------------------------------
    // Step 3: Compute softmax output
    //--------------------------------------------------
    for (i = 0; i < M; i = i + 1)
    begin
        for (j = 0; j < N; j = j + 1)
        begin
            // 除法計算 softmax
            // 加上「除法前加上一半除數」的方法來模擬四捨五入
            o_2D[i][j] = (sum_exp[i] == 0) ? 0 : ((exp_2D[i][j] * 256) + (sum_exp[i] >> 1)) / sum_exp[i];
        end
    end

    //--------------------------------------------------
    // Step 4: Reshape 2D output to 1D
    //--------------------------------------------------
    o_valid = 1'b1; // 輸出永遠有效
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            o_1D[(i*N + j +1)*O_LEN -1 -: O_LEN] = o_2D[i][j];
end

endmodule
