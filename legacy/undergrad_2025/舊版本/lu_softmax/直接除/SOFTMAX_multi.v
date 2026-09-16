module SOFTMAX #(
           parameter M           = 4,
           parameter N           = 4,
           parameter I_LEN      = 8,
           parameter O_LEN     = 8,
           parameter CHUNK = 2
       )(
           input clk,
           input rst,
           input [M*N*I_LEN-1:0] i_1D,
           input i_valid,

           output reg [M*N*O_LEN-1:0] o_1D,
           output wire o_valid
       );

reg [I_LEN-1:0] i_2D [0: M-1][0: N-1]; // 輸入重塑為2D陣列
reg [I_LEN-1:0] row_max_w, row_max_r; // 每一row的最大值, 會隨時更新

reg [O_LEN+1:0] sum_exp_w, sum_exp_r; // exp的總和 多2bit 避免overflow
reg [I_LEN-1:0] diff_w; // 每個值跟max的差值

reg [O_LEN-1:0] o_2D_w [0: M-1][0: N-1]; // 輸出的2D陣列, 會先暫存exp,  接著再經過除法!!
reg [O_LEN-1:0] o_2D_r [0: M-1][0: N-1]; // 輸出的2D陣列, 會先暫存exp,  接著再經過除法!!

reg o_valid_w, o_valid_r;
reg [6:0] m0_w, m0_r;
reg [6:0] n0_w, n0_r;
reg [15:0] tmp;

assign o_valid = o_valid_r;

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
    // default values
    //--------------------------------------------------
    o_valid_w = o_valid_r;
    m0_w = m0_r;
    n0_w = n0_r;
    row_max_w = row_max_r;
    sum_exp_w = sum_exp_r;
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            o_2D_w[i][j] = o_2D_r[i][j];

    //  Reshape 2D output to 1D
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            o_1D[(i*N + j +1)*O_LEN -1 -: O_LEN] = o_2D_r[i][j];

    //--------------------------------------------------
    //
    //--------------------------------------------------
    if (i_valid)
    begin
        if (n0_r < N)
        begin
            //----------------
            //找 chunk 內的最大值
            //---------------
            for (i = 0; i < CHUNK; i = i + 1)
            begin
                if (i_2D[m0_r][n0_r + i] > row_max_w)
                    row_max_w = i_2D[m0_r][n0_r + i];
            end

            //----------------
            // 比較目前 chunk 最大值 和 目前 row 最大值 有沒有更大
            //---------------
            if (row_max_w > row_max_r) //找到更大值
            begin
                row_max_w = row_max_w;
                //----------------
                // 更新之前chuck 的 exp
                //---------------
                for (i = 0; i < N; i = i + 1)
                begin
                    if (i < n0_r)
                    begin
                        diff_w = row_max_w - row_max_r; // 用新的 max 減掉舊的 max
                        // 位移
                        o_2D_w[m0_r][i] = (o_2D_r[m0_r][i] >> diff_w);
                    end
                end
                //----------------
                // 計算現在 chunk 的 exp
                //---------------
                for (i = 0; i < CHUNK; i = i + 1)
                begin
                    diff_w = row_max_w - i_2D[m0_r][n0_r + i];
                    // 位移
                    o_2D_w[m0_r][n0_r + i] = (diff_w > 7) ? 8'b0 : (8'b1000_0000 >> diff_w);
                end
                //----------------
                // 計算 sum
                //---------------
                sum_exp_w = sum_exp_r >> (row_max_w - row_max_r); // 更新之前累積的 sum
                for (i= 0; i < CHUNK; i = i + 1)
                    sum_exp_w = sum_exp_w + o_2D_w[m0_r][n0_r + i]; //累加 chunk 的 exp
            end
            else
            begin
                row_max_w = row_max_r;
                //----------------
                // 計算現在 chunk 的 exp
                //---------------
                for (i = 0; i < CHUNK; i = i + 1)
                begin
                    diff_w = row_max_w - i_2D[m0_r][n0_r + i];
                    // 位移
                    o_2D_w[m0_r][n0_r + i] = (diff_w > 7) ? 8'b0 : (8'b1000_0000 >> diff_w);
                end
                //----------------
                // 計算 sum
                //---------------
                sum_exp_w = sum_exp_r;
                for (i= 0; i < CHUNK; i = i + 1)
                    sum_exp_w = sum_exp_w + o_2D_w[m0_r][n0_r + i]; //累加 chunk 的 exp
            end

            //----------------
            //更新 index
            //---------------
            n0_w = n0_r + CHUNK;
        end
        else // 進行除法運算
        begin
            //----------------
            // 計算 softmax 輸出
            //---------------
            for (i = 0; i < N; i = i + 1)
            begin
                // 除法計算 softmax
                // 加上「除法前加上一半除數」的方法模擬四捨五入

                tmp = ((o_2D_r[m0_r][i] * 256) + (sum_exp_r >> 1)) / sum_exp_r;
                if (tmp > 255) //飽和, 所以輸出 8'b1111_1111 表示 1.0
                    o_2D_w[m0_r][i] = 8'd255;
                else
                    o_2D_w[m0_r][i] = tmp[7:0];

            end

            //----------------
            //更新 index
            //---------------
            m0_w = m0_r + 1;
            n0_w = 0;
            row_max_w = 0;
            sum_exp_w = 0;
        end
    end


    if (m0_r == M)
    begin
        o_valid_w = 1'b1; // 全部計算完畢，輸出有效
    end
end


//--------------------------------------------------
// Sequential Logic
//--------------------------------------------------
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        o_valid_r <= 1'b0;
        m0_r <= 0;
        n0_r <= 0;
        row_max_r <= 0;
        sum_exp_r <= 0;
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                o_2D_r[i][j] <= 0;
    end
    else
    begin
        o_valid_r <= o_valid_w;
        m0_r <= m0_w;
        n0_r <= n0_w;
        row_max_r <= row_max_w;
        sum_exp_r <= sum_exp_w;
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                o_2D_r[i][j] <= o_2D_w[i][j];
    end
end
endmodule
