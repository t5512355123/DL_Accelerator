module PER_M_SCALE #(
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
           input [out_len *VL *AD -1 :0] C_partial_1D,
           input done_partial,

           // PER_M_SCALE
           input [16*16-1:0] M_scale , // M_scale for each AD

           output reg [640 -1 :0] C_scaled_1D,
           output reg [4:0] cnt_scale, //表示有輸出
           output reg done_scale //表示有輸出
       );

reg [out_len-1:0] C_partial [0:VL-1][0:AD-1];
reg [16-1:0] M_scale_array [0:AD-1];
reg [40-1:0] C_scaled [0:AD-1];


// C_scaled 2D array to 1D array
genvar ci;
generate
    for (ci = 0; ci < AD; ci = ci + 1)
    begin : gen_ci
        always @(*)
        begin
            C_scaled_1D[(ci+1)*40-1 -: 40] = C_scaled[ci];
        end
    end
endgenerate
// M_scale 1D array to 2D array
genvar mi;
generate
    for (mi = 0; mi < AD; mi = mi + 1)
    begin : gen_mi
        always @(*)
        begin
            M_scale_array[mi] = M_scale[(mi+1)*16-1 -: 16];
        end
    end
endgenerate

//----------------------------------------------------------------//
integer i, j;

always @(*)
begin
    //預設值
    done_scale = 0;
    for (j = 0; j < AD; j = j + 1)
        C_scaled[j] = 0;

    // 計算
    if (cnt_scale > 0)
    begin
        done_scale = 1;
        for (j = 0; j < AD; j = j + 1)
        begin
            // C_scaled[j] = C_partial[16-cnt_scale][j] * M_scale[(j+1)*16-1 -: 16];
            C_scaled[j] = C_partial[VL - cnt_scale][j] * M_scale_array[j];
        end
    end

end

always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        cnt_scale <= 0;
        for (i = 0; i < VL; i = i + 1)
        begin
            for (j = 0; j < AD; j = j + 1)
            begin
                C_partial[i][j] <= 0;
            end
        end
    end
    else
    begin
        if (cnt_scale > 0)
            cnt_scale <= cnt_scale - 1;
        else
            cnt_scale <= 0;

        //因為C_partial_1D只會維持一個週期，所以需要保存起來
        if (done_partial)
        begin
            cnt_scale <= 16;
            for (i = 0; i < VL; i = i + 1)
            begin
                for (j = 0; j < AD; j = j + 1)
                begin
                    C_partial[i][j] <= C_partial_1D[(i*AD + j + 1)*out_len-1 -: out_len];
                end
            end
        end
    end
end

endmodule
