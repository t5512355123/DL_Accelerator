module acc #(parameter K = 256,
             parameter VS_int4 = 64,     // Vector Size
             parameter VL = 16,     // Vector Lanes
             parameter AD = 16     // Accumulation Depth
            )(
           input wire i_clk,
           input wire i_rst_n,
           input wire i_valid,      // start signal from core
           output wire o_acc_ready,     // ready signal to core
           output wire o_acc_valid,     // data valid signal to core

           output wire o_acc_last_vector,  // indicate the last vector chunk 告訴scaled可以開始了

           input [1:0] i_mode, // 00:INT4_VSQ, 01:INT4, 10:INT8  會影響什麼時候累加結束 (K/VS不同)
           input wire [22 *VL -1 :0] i_mac,
           output wire [24 *VL *AD -1 :0] o_acc
       );


// ============================================================
// Registers and Wires
// ============================================================
localparam IDLE      = 1'b0,
           BUSY      = 1'b1;
reg  state_w, state_r;
reg [24 *VL *AD -1 :0] acc_w, acc_r;
reg [5 -1 :0] ad_cnt_w, ad_cnt_r;
reg [5 -1 :0] vector_cnt_w, vector_cnt_r;    //看到第幾個vector chunk了
reg ready_w, ready_r;
reg valid_w, valid_r;
reg last_vector_w, last_vector_r;
reg [2:0] pipeline_delay_cnt_w, pipeline_delay_cnt_r;
integer i, j;

// =============================================================
// Assignments
// =============================================================
assign o_acc = acc_r;
assign o_acc_ready = ready_r;
assign o_acc_valid = valid_r;
assign o_acc_last_vector = last_vector_r;

// ============================================================
// Next State Logic
// ============================================================
always @(*)
begin
    // default
    state_w = state_r;

    case (state_r)
        IDLE:
        begin
            if (i_valid && pipeline_delay_cnt_r == 6)
                state_w = BUSY;
        end
        BUSY:
        begin
            if (!i_valid)
                state_w = IDLE;
        end
    endcase
end

// ============================================================
// Sequential Logic
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        state_r <= IDLE;
        acc_r <= 0;
        ad_cnt_r <= 0;
        vector_cnt_r <= 0;
        ready_r <= 1'b1;
        valid_r <= 1'b0;
        last_vector_r <= 1'b0;
        pipeline_delay_cnt_r <= 0;
    end
    else
    begin
        state_r <= state_w;
        acc_r <= acc_w;
        ad_cnt_r <= ad_cnt_w;
        vector_cnt_r <= vector_cnt_w;
        ready_r <= ready_w;
        valid_r <= valid_w;
        last_vector_r <= last_vector_w;
        pipeline_delay_cnt_r <= pipeline_delay_cnt_w;
    end
end

// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    //-------------------------------------------
    // default
    //-------------------------------------------
    acc_w = (!valid_r)? acc_r: 0;       // 輸出之後清除累加值
    ad_cnt_w = ad_cnt_r;
    vector_cnt_w = vector_cnt_r;
    ready_w = ready_r;
    valid_w = 1'b0;
    last_vector_w = last_vector_r;
    pipeline_delay_cnt_w = pipeline_delay_cnt_r;

    //-------------------------------------------
    // State Machine
    //-------------------------------------------
    case (state_r)
        IDLE:
        begin
            ready_w = 1'b1;
            acc_w = 0;
            ad_cnt_w = 0;
            vector_cnt_w = 0;
            last_vector_w = 1'b0;
            pipeline_delay_cnt_w = 0;
            if (i_valid)
            begin
                ready_w = 1'b0;
                pipeline_delay_cnt_w = pipeline_delay_cnt_r + 1;
            end

        end
        BUSY:
        begin
            ready_w = 1'b0;
            //-----------------------------------
            // 累加 MAC 結果
            //-----------------------------------
            for (i = 0; i < VL; i = i + 1)
            begin
                // 右側都是 signed!!
                // 第一個 Accumulation Depth 時, 直接存入
                acc_w[24 *AD *i + 24 *ad_cnt_r +: 24] =
                $signed(acc_r[24 *AD *i + 24 *ad_cnt_r +: 24] & ({24{!valid_r}})) +
                $signed(i_mac[22 *i +: 22]);
            end

            //-----------------------------------
            // 更新 Accumulation Depth 計數器
            //-----------------------------------
            if (ad_cnt_r == AD -1)
            begin
                ad_cnt_w = 0;
                // 更新 Vector Size 計數器
                // INT4: K/VS_int4
                // INT8: K/VS_int8 = (K/VS_int4)*2
                if (vector_cnt_r == ((K/VS_int4)<<(i_mode[1])) -1)
                begin
                    vector_cnt_w = 0;
                    valid_w = 1'b1;   // 全部累加完成, 輸出有效
                end
                else
                begin
                    vector_cnt_w = vector_cnt_r + 1;
                end
            end
            else
            begin
                ad_cnt_w = ad_cnt_r + 1;
            end

            //-----------------------------------
            // 顯示是否為最後一個 vector chunk
            //-----------------------------------
            if (vector_cnt_r == ((K/VS_int4)<<(i_mode[1])) -1)
                last_vector_w = 1'b1;
            else
                last_vector_w = 1'b0;
        end
    endcase
end

endmodule
