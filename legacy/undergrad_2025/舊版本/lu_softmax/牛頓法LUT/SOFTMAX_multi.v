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

reg [O_LEN:0] sum_exp_w, sum_exp_r; // exp的總和
reg [O_LEN-1:0] diff_w; // 每個值跟max的差值

reg [O_LEN-1:0] o_2D_w [0: M-1][0: N-1]; // 輸出的2D陣列, 會先暫存exp,  接著再經過除法!!
reg [O_LEN-1:0] o_2D_r [0: M-1][0: N-1]; // 輸出的2D陣列, 會先暫存exp,  接著再經過除法!!

reg o_valid_w, o_valid_r;
reg [6:0] m0_w, m0_r;
reg [6:0] n0_w, n0_r;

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

    //--------------------------------------------------
    //
    //--------------------------------------------------
    if (m0_r == M)
    begin
        o_valid_w = 1'b1; // 全部計算完畢，輸出有效
        //--------------------------------------------------
        //  Reshape 2D output to 1D
        //--------------------------------------------------
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                o_1D[(i*N + j +1)*O_LEN -1 -: O_LEN] = o_2D_r[i][j];
    end
    else
    begin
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
                    // 加上「除法前加上一半除數」的方法來模擬四捨五入
                    // o_2D_w[m0_r][i] = (sum_exp_r == 0) ? 0 : ((o_2D_r[m0_r][i] * 256) + (sum_exp_r >> 1)) / sum_exp_r;
                    o_2D_w[m0_r][i] = (sum_exp_r == 0) ? 0 : (o_2D_r[m0_r][i] * inv_Newton(sum_exp_r) +( 1<<7)) >> 8; // 使用乘以倒數的方式進行除法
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


function [15:0] LUT_128word;
    input [4:0] in;
    reg [15:0] inv_lut[0:127];
    begin
        inv_lut[  0] = 16'd 7294; // 1/  8.984 ≈ 0.111304
        inv_lut[  1] = 16'd 2626; // 1/ 24.953 ≈ 0.040075
        inv_lut[  2] = 16'd 1601; // 1/ 40.922 ≈ 0.024437
        inv_lut[  3] = 16'd 1152; // 1/ 56.891 ≈ 0.017578
        inv_lut[  4] = 16'd  899; // 1/ 72.859 ≈ 0.013725
        inv_lut[  5] = 16'd  738; // 1/ 88.828 ≈ 0.011258
        inv_lut[  6] = 16'd  625; // 1/104.797 ≈ 0.009542
        inv_lut[  7] = 16'd  543; // 1/120.766 ≈ 0.008281
        inv_lut[  8] = 16'd  479; // 1/136.734 ≈ 0.007313
        inv_lut[  9] = 16'd  429; // 1/152.703 ≈ 0.006549
        inv_lut[ 10] = 16'd  389; // 1/168.672 ≈ 0.005929
        inv_lut[ 11] = 16'd  355; // 1/184.641 ≈ 0.005416
        inv_lut[ 12] = 16'd  327; // 1/200.609 ≈ 0.004985
        inv_lut[ 13] = 16'd  303; // 1/216.578 ≈ 0.004617
        inv_lut[ 14] = 16'd  282; // 1/232.547 ≈ 0.004300
        inv_lut[ 15] = 16'd  264; // 1/248.516 ≈ 0.004024
        inv_lut[ 16] = 16'd  248; // 1/264.484 ≈ 0.003781
        inv_lut[ 17] = 16'd  234; // 1/280.453 ≈ 0.003566
        inv_lut[ 18] = 16'd  221; // 1/296.422 ≈ 0.003374
        inv_lut[ 19] = 16'd  210; // 1/312.391 ≈ 0.003201
        inv_lut[ 20] = 16'd  200; // 1/328.359 ≈ 0.003045
        inv_lut[ 21] = 16'd  190; // 1/344.328 ≈ 0.002904
        inv_lut[ 22] = 16'd  182; // 1/360.297 ≈ 0.002775
        inv_lut[ 23] = 16'd  174; // 1/376.266 ≈ 0.002658
        inv_lut[ 24] = 16'd  167; // 1/392.234 ≈ 0.002549
        inv_lut[ 25] = 16'd  161; // 1/408.203 ≈ 0.002450
        inv_lut[ 26] = 16'd  155; // 1/424.172 ≈ 0.002358
        inv_lut[ 27] = 16'd  149; // 1/440.141 ≈ 0.002272
        inv_lut[ 28] = 16'd  144; // 1/456.109 ≈ 0.002192
        inv_lut[ 29] = 16'd  139; // 1/472.078 ≈ 0.002118
        inv_lut[ 30] = 16'd  134; // 1/488.047 ≈ 0.002049
        inv_lut[ 31] = 16'd  130; // 1/504.016 ≈ 0.001984
        LUT_128word = inv_lut[in];
    end
endfunction

function [15:0] inv_Newton;  // Q0.16 output
    input [8:0] in;
    reg [15:0] x0, x1, x2;
    reg [24:0] mult_temp;     // Q9.16
    begin
        // 初始值：查表
        x0 = LUT_128word(in[8:4]);   // <-- 改這裡

        // 第一次迭代
        mult_temp = in * x0;                 // Q9.16
        x1 = x0 * ((2<<16) - (mult_temp >> 0)) >> 16;  // Newton step

        // 第二次迭代
        mult_temp = in * x1;                 // Q9.16
        x2 = x1 * ((2<<16) - (mult_temp >> 0)) >> 16;  // Newton step

        inv_Newton = x2;
    end
endfunction
endmodule
