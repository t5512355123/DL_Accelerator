module scale #(parameter VL = 16,     // Vector Lanes
               parameter AD = 16     // Accumulation Depth
              )(
           input wire i_clk,
           input wire i_rst_n,

           input wire                       i_acc_last_vector,  // from acc module
           input wire [24 *VL *AD -1 :0]    i_acc,
           input wire [16 -1 :0]            i_ab_scale,
           output wire                      o_scale_valid,
           output wire [640 -1 :0]          o_scale
       );

// ============================================================
// Registers and Wires
// ============================================================
integer i, j;
reg [640 -1 :0] scale_r, scale_w;
reg scale_valid_r, scale_valid_w;
reg [5 -1 :0] ad_cnt_r, ad_cnt_w;

// =============================================================
// Assignments
// =============================================================
assign o_scale = scale_r;
assign o_scale_valid = scale_valid_r;

// ============================================================
// Sequential Logic
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        scale_r <= 0;
        scale_valid_r <= 1'b0;
        ad_cnt_r <= 0;
    end
    else
    begin
        scale_r <= scale_w;
        scale_valid_r <= scale_valid_w;
        ad_cnt_r <= ad_cnt_w;
    end
end

// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // default
    scale_w = 0;
    scale_valid_w = 1'b0;
    ad_cnt_w = ad_cnt_r;

    //-----------------------------------
    // 處理 Scaling
    //-----------------------------------
    if (!i_acc_last_vector)
    begin
        ad_cnt_w = 0;
    end
    else
    begin
        ad_cnt_w = ad_cnt_r + 1;
        scale_valid_w = 1'b1;
        //-----------------------------------
        for (i = 0; i < VL; i = i + 1)
        begin
            // scale_w sign_Q24.16 = i_acc sign_Q24.0 * i_ab_scale unsige_Q0.16
            if (i_ab_scale == 16'hFFFF) // scale by 1 就是不變
            begin
                scale_w[40 *i +: 40] = i_acc[24 *AD *i + ad_cnt_r *24 +: 24] << 16;
            end
            else
            begin
                scale_w[40 *i +: 40] = $signed(i_acc[24 *AD *i + ad_cnt_r *24 +: 24]) * $signed({1'b0 ,i_ab_scale});
            end

        end
    end
end

endmodule
