module BIAS #(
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
           //從PER_M_SCALE來
           input done_scale,
           input [640-1:0] C_scaled_1D, //640 bit
           //從BIAS_BUF來
           input [16*16-1:0] bias_1D, //16個bias 每個16 bit

           output reg [640 -1 :0] C_bias_1D, //640 bit
           output reg [4:0] cnt_bias, //表示有輸出 告訴BIAS_BUF
           output reg done_bias
       );

reg [40-1:0] C_scaled [0:AD-1];
reg [16-1:0] BIAS_array [0:AD-1];
reg signed [40-1:0] C_bias [0:AD-1];

function signed [out_len-1:0] ReLU;
    input signed [out_len-1:0] in;
    begin
        if (in[out_len-1] == 1'b1) //負數
            ReLU = 0;
        else
            ReLU = in;
    end
endfunction

integer i;
always @(*)
begin
    done_bias = cnt_bias != 0;

    for (i = 0; i < AD; i = i + 1)
    begin
        // 把輸入的1D to 2D
        BIAS_array[i] = bias_1D[(i+1)*16-1 -: 16];
        //加上bias
        // C_bias[i] = $signed(C_scaled[i]) + $signed({{24{BIAS_array[i][15]}}, BIAS_array[i]});
        C_bias[i] = ReLU($signed(C_scaled[i]) + $signed({{24{BIAS_array[i][15]}}, BIAS_array[i]}));
        //把輸出2D to 1D
        C_bias_1D[(i+1)*40-1 -: 40] = C_bias[i];
    end
end

// 告訴外部處理好了
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        cnt_bias <= 0;
        for (i = 0; i < AD; i = i + 1)
            C_scaled[i] <= 0;
    end
    else
    begin
        for (i = 0; i < AD; i = i + 1)
            C_scaled[i] <= C_scaled_1D[(i+1)*40-1 -: 40];

        if (done_scale && cnt_bias == 0) //第一筆
        begin
            cnt_bias <= 16;
            // 把輸入的1D to 2D
        end
        else
        begin

            cnt_bias <= (cnt_bias == 0)? 0 : cnt_bias - 1;
        end
    end
end
endmodule
