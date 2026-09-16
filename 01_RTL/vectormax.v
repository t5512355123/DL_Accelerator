module vectormax #(
           parameter VS_int4 = 64,     // Vector Size
           parameter VL = 16,     // Vector Lanes
           parameter AD = 16     // Accumulation Depth
       )(
           input wire i_clk,
           input wire i_rst_n,
           input wire i_truncated_valid,
           input wire [256 -1 :0] i_truncated,

           output wire [256 -1 :0] o_vectormax,
           output wire o_vectormax_valid,

           // for quantize buffer
           output wire [6 -1 :0] o_vs_cnt,

           // for reciprocal module
           output wire [16 -1 :0] o_vectormax_to_reciprocal,
           output wire o_vectormax_valid_to_reciprocal
       );

// ============================================================
// Registers and Wires
// ============================================================
integer i, j;

localparam CAL_MAX = 1'b0,
           CAL_RECIPROCAL = 1'b1;
reg state_r, state_w;

reg [256 -1 :0] vectormax_r, vectormax_w;
reg vectormax_valid_r, vectormax_valid_w;
reg [16 -1 :0] truncated_abs_w [0 :VL -1];
reg [6 -1 :0] vs_cnt_r, vs_cnt_w;           // 計算倒數時也用來計算AD_cnt
reg vectormax_valid_to_reciprocal_w, vectormax_valid_to_reciprocal_r;

// =============================================================
// Assignments
// =============================================================
assign o_vectormax = vectormax_r;
assign o_vectormax_valid = vectormax_valid_r;
assign o_vectormax_to_reciprocal = vectormax_r[vs_cnt_r*16 +:16];
assign o_vectormax_valid_to_reciprocal = vectormax_valid_to_reciprocal_r;
assign o_vs_cnt = vs_cnt_r;

// ============================================================
// Sequential Logic
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        state_r <= CAL_MAX;
        vectormax_r <= 0;
        vectormax_valid_r <= 1'b0;
        vs_cnt_r <= 0;
        vectormax_valid_to_reciprocal_r <= 1'b0;
    end
    else
    begin
        state_r <= state_w;
        vectormax_r <= vectormax_w;
        vectormax_valid_r <= vectormax_valid_w;
        vs_cnt_r <= vs_cnt_w;
        vectormax_valid_to_reciprocal_r <= vectormax_valid_to_reciprocal_w;
    end
end

// ============================================================
// Next State Logic
// ============================================================
always @(*)
begin
    // default
    state_w = state_r;

    case (state_r)
        CAL_MAX:
        begin
            if (o_vectormax_valid)
                state_w = CAL_RECIPROCAL;
        end

        CAL_RECIPROCAL:
        begin
            if (vs_cnt_r == AD -1)
                state_w = CAL_MAX;
        end
    endcase
end



// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // default
    vectormax_w = vectormax_r;
    vectormax_valid_w = 1'b0;
    vs_cnt_w = vs_cnt_r;
    vectormax_valid_to_reciprocal_w = 1'b0;
    for (i = 0; i < VL; i = i + 1)
        truncated_abs_w[i] = 0;

    //---------------------------------------------
    // Process
    //---------------------------------------------

    case (state_r)
        CAL_MAX:
        begin
            if (i_truncated_valid)
            begin
                // 把truncated的每個lane取出來比較, 記得truncated 是 signed Q7.9
                // 所以要轉為絕對值來比較大小
                for (i = 0; i < VL; i = i + 1)
                    if (i_truncated[i*16 +15] == 1'b1) // negative
                        truncated_abs_w[i] = ~i_truncated[i*16 +:16] + 1'b1;
                    else
                        truncated_abs_w[i] = i_truncated[i*16 +:16];

                // scan all vector lanes
                for (i = 0; i < VL; i = i + 1)
                begin
                    if (truncated_abs_w[i] > vectormax_r[i*16 +:16])
                        vectormax_w[i*16 +:16] = truncated_abs_w[i];
                end

                // update cnt
                vs_cnt_w = vs_cnt_r + 1'b1;
                if (vs_cnt_r == VS_int4 -1)
                begin
                    vectormax_valid_w = 1'b1;
                    vs_cnt_w = 6'b111111;
                end
            end
        end

        CAL_RECIPROCAL:
        begin
            // 結束之後清除結果
            if (vs_cnt_r == AD -1)
            begin
                vectormax_w = 0;
                vs_cnt_w = 0;
            end
            else
            begin
                vectormax_valid_to_reciprocal_w = 1'b1;
                vs_cnt_w = vs_cnt_r + 1'b1;
            end
        end
    endcase
end

endmodule
