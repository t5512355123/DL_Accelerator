module ROW_CONV #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64,   // Cols of B, cols of C
           parameter word_len  = 8    // Bit-width of each output element
       )(
           input clk,
           input rst,

           input [N *word_len -1 :0] i_1D,
           input i_valid,

           output [word_len *M *N -1 :0] o_1D,
           output o_valid
       );
//============================================================================
// registers & wires
//============================================================================
reg [9:0] m0_w, m0_r;
reg valid_r, valid_w;
reg [word_len-1:0] data_array_w [0:M-1][0:N-1], data_array_r [0:M-1][0:N-1];

integer i,j;

assign o_valid = valid_r;
genvar mi, nj;
generate
    for (mi = 0; mi < M; mi = mi + 1)
    begin : gen_mi
        for (nj = 0; nj < N; nj = nj + 1)
        begin : gen_nj
            assign o_1D[(mi*N + nj + 1)*word_len-1 -: word_len] = data_array_r[mi][nj];
        end
    end
endgenerate
//============================================================================
// sequential logic
//============================================================================
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        m0_r <= 10'd0;
        valid_r <= 1'b0;
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                data_array_r[i][j] <= {word_len{1'b0}};
    end
    else
    begin
        m0_r <= m0_w;
        valid_r <= valid_w;
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                data_array_r[i][j] <= data_array_w[i][j];
    end
end
//============================================================================
// combinational logic
//============================================================================
always @(*)
begin
    //----------------------------
    // default values
    //----------------------------
    m0_w = m0_r;
    valid_w = 1'b0;
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            data_array_w[i][j] = data_array_r[i][j];

    //----------------------------
    // main code
    //----------------------------
    if (i_valid && !valid_r)
    begin
        // 載入該row資料
        for (j = 0; j < N; j = j + 1)
            data_array_w[m0_r][j] = i_1D[(j+1)*word_len-1 -: word_len];

        // 計數
        if (m0_r == M-1)
        begin
            valid_w = 1'b1;
        end
        else
            m0_w = m0_r + 1;
    end

    if (valid_r)
        valid_w = 1'b1;
end



endmodule
