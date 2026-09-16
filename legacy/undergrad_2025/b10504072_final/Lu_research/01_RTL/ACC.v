module ACC #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64,   // Cols of B, cols of C
           parameter VL       = 16,
           parameter AD      = 16,
           parameter word_len = 8,    // Bit-width of each element
           parameter out_len  = 24    // Bit-width of each output element
       )(
           input wire clk,
           input wire rst,
           input wire [1:0] mode, // 00: INT8, 01: INT4, 10: INT4_VSQ

           //迴圈變數
           input wire [8:0] m0, n0, k0, ad0,
           input wire done_counter,
           input wire [out_len *VL *AD -1 :0] Collector_w_1D,

           output reg [out_len *VL *AD -1 :0] Collector_1D,  //餵回去給MAC

           //送下去給PPU或是結果收集器
           output reg done_partial,
           output reg [out_len *VL *AD -1 :0] C_partial_1D

       );

parameter VS_int8 = 32;
parameter VS_int4 = 64;

parameter INT8 = 2'b00;
parameter INT4 = 2'b01;
parameter INT4_VSQ = 2'b10;

wire [6:0] VS = (mode==INT8)? VS_int8 : VS_int4;

// Collector to 2D array
reg [out_len-1:0] Collector [0:VL-1][0:AD-1];
reg [out_len-1:0] C_partial [0:VL-1][0:AD-1];

wire [out_len-1:0] Collector_w [0:VL-1][0:AD-1];
// 將1D Collector_w_1D 轉回2D Collector_w
genvar vi, vj;
generate
    for (vi = 0; vi < VL; vi = vi + 1)
    begin : gen_vi
        for (vj = 0; vj < AD; vj = vj + 1)
        begin : gen_vj
            assign Collector_w[vi][vj] = Collector_w_1D[(vi*AD + vj + 1)*out_len-1 -: out_len];
        end
    end
endgenerate

// 將2D Collector 轉回1D Collector_1D
genvar v2i, v2j;
generate
    for (v2i = 0; v2i < VL; v2i = v2i + 1)
    begin : gen_v2i
        for (v2j = 0; v2j < AD; v2j = v2j + 1)
        begin : gen_v2j
            always @(*)
            begin
                Collector_1D[(v2i*AD + v2j + 1)*out_len-1 -: out_len] = Collector[v2i][v2j];
            end
        end
    end
endgenerate

// 將2D C_partial_r 轉回1D C_partial
genvar v3i, v3j;
generate
    for (v3i = 0; v3i < VL; v3i = v3i + 1)
    begin : gen_v3i
        for (v3j = 0; v3j < AD; v3j = v3j + 1)
        begin : gen_v3j
            always @(*)
            begin
                C_partial_1D[(v3i*AD + v3j + 1)*out_len-1 -: out_len] = C_partial[v3i][v3j];
            end
        end
    end
endgenerate


// ---------------------累加------------------------//
integer i, j;

always @(*)
begin
    // default
    done_partial = 0;
    for (i = 0; i < VL; i = i + 1)
    begin
        for (j = 0; j < AD; j = j + 1)
        begin
            C_partial[i][j] = 0;
        end
    end

    if (k0 == K-VS && ad0 == AD-1)
    begin
        done_partial = 1 && !done_counter;
        for (i = 0; i < VL; i = i + 1)
        begin
            for (j = 0; j < AD; j = j + 1)
            begin
                if (j == AD-1)
                    C_partial[i][j] = Collector_w[i][j];
                else
                    C_partial[i][j] = Collector[i][j];
            end
        end
    end
end

always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        // reset Collector矩陣
        for (i = 0; i < VL; i = i + 1)
        begin
            for (j = 0; j < AD; j = j + 1)
            begin
                Collector[i][j] <= 0;
            end
        end
    end
    else
    begin
        //迴圈開始
        for (i = 0; i < VL; i = i + 1)
        begin
            Collector[i][ad0] <= Collector_w[i][ad0];
        end

        // Collector寫回C_out
        if (k0 == K-VS && ad0 == AD-1)
        begin
            for (i = 0; i < VL; i = i + 1)
            begin
                for (j = 0; j < AD; j = j + 1)
                begin
                    if (j == AD-1)
                        // 最後一列因為上層collector還沒寫入mult_out所以要加上
                        Collector[i][j] <= 0; // reset Collector after writing back
                    else
                        Collector[i][j] <= 0; // reset Collector after writing back
                end
            end
        end
    end
end
endmodule
