module softmax_core #(parameter N = 128,
                      parameter VL = 16     // Vector Lanes
                     )(
           input i_clk,
           input i_rst_n,

           // first pass from truncate
           input wire i_truncated_valid,
           input wire [16 *16 -1:0] i_truncated,
           output wire [$clog2(N) -1 :0] o_n1_cnt,  // to tell Buffer where to write

           //reciprocal
           output wire o_d_valid,
           output wire [26 -1 :0] o_d,
           input wire i_reciprocal_valid,
           input wire [18 -1 :0] i_reciprocal,
           input wire [4     :0] i_reciprocal_shift,

           // second pass from buffer
           output wire [$clog2(N) -1:0] o_raddr,
           input wire [16 *16 -1:0] i_rdata,

           output wire o_softmax_valid,
           output wire [16 *16 -1:0] o_softmax
       );

// ============================================================
// Registers and Wires
// ============================================================
localparam IDLE = 2'b00,
           COLLECT_RECIPROCAL = 2'b01,
           SECOND_PASS = 2'b10;
reg [1:0] state_r, state_w;

integer i, j;
reg softmax_valid_r, softmax_valid_w;
reg softmax_valid_rr;  // to delay 1 cycle for output valid
reg [16 *16 -1:0] softmaxed_r, softmaxed_w;
reg [$clog2(N) -1:0] raddr_r, raddr_w;

reg [16 -1:0] delta_w [0:15], delta_r [0:15];
reg [16 -1:0] phase2_delta_w [0:15], phase2_delta_r [0:15];
reg [42 -1:0] mul_w [0:15];
reg [42 -1:0] phase2_mul_w [0:15];
reg signed [16 -1:0] max1_w [0:15], max1_r [0:15], max1_rr[0:15];
reg signed [16 -1:0] max2_w [0:15], max2_r [0:15];
reg [26 -1:0] d1_w[0:15], d1_r[0:15];
reg [26 -1:0] d2_w[0:15], d2_r[0:15];
reg [$clog2(N) -1 +1 :0] n1_cnt_w, n1_cnt_r;       // first pass counter
reg [$clog2(N) -1 +1 :0] n2_cnt_w, n2_cnt_r;       // second pass counter
reg start_second_pass_w, start_second_pass_r, start_second_pass_rr;
reg [16 *16 -1:0] i_truncated_r;
reg i_truncated_valid_r;

reg [3     :0] idx_w, idx_r;
reg [3     :0] collect_idx_w, collect_idx_r;
reg [18 -1 :0] reciprocal_r[0:15], reciprocal_w[0:15];
reg [4     :0] reciprocal_shift_r[0:15], reciprocal_shift_w[0:15];


// =============================================================
// Assignments
// =============================================================
assign o_softmax_valid = softmax_valid_rr;   //用delay的
assign o_softmax = softmaxed_r;
assign o_raddr = raddr_r;
assign o_d_valid = (state_r == COLLECT_RECIPROCAL);
assign o_d = d2_r[idx_r];
assign o_n1_cnt = n1_cnt_r[$clog2(N) -1 :0];
// ============================================================
// Instantiations
// ============================================================
reg [9 -1 :0] exp2_addr_w[0:15];
wire [16 -1 :0] exp2_out_w[0:15];
reg [16 -1:0] exp2_out_r[0:15];
genvar gv;
generate
    for (gv = 0; gv < VL; gv = gv +1)
    begin : GEN_EXP2_LUT
        softmax_exp2_lut softmax_exp2_lut_inst (
                             .i_addr(exp2_addr_w[gv]),
                             .o_out(exp2_out_w[gv])
                         );
    end
endgenerate
reg [9 -1 :0] phase2_exp2_addr_w [0:VL -1];
wire [16 -1 :0] phase2_exp2_out_w[0:VL -1];
reg [16 -1:0] phase2_exp2_out_r  [0:VL -1];
genvar ga;
generate
    for (ga = 0; ga < VL; ga = ga +1)
    begin : PHASE2_GEN_EXP2_LUT
        softmax_exp2_lut softmax_exp2_lut_inst (
                             .i_addr(phase2_exp2_addr_w[ga]),
                             .o_out(phase2_exp2_out_w[ga])
                         );
    end
endgenerate

// ============================================================
// Next State Logic
// ============================================================
always @(*)
begin
    state_w = state_r;

    case (state_r)
        IDLE:
        begin
            if (start_second_pass_rr)
                state_w = COLLECT_RECIPROCAL;
        end
        COLLECT_RECIPROCAL:
        begin
            if (collect_idx_r == 4'd15 && i_reciprocal_valid)
                state_w = SECOND_PASS;
        end
        SECOND_PASS:
        begin
            if (n2_cnt_r == N -1 +1) // 多一週期讓valid_delay多一週期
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
        softmax_valid_r <= 1'b0;
        softmax_valid_rr <= 1'b0;
        softmaxed_r <= 0;
        raddr_r <= 0;
        n1_cnt_r <= 0;
        n2_cnt_r <= 0;
        start_second_pass_r <= 1'b0;
        start_second_pass_rr <= 1'b0;
        idx_r <= 0;
        collect_idx_r <= 0;
        i_truncated_r <= 0;
        i_truncated_valid_r <= 0;
        for (i = 0; i < VL; i = i +1)
        begin
            max1_r[i] <= 16'h8000;  // minimum signed value
            max1_rr[i] <= 0;  // minimum signed value
            max2_r[i] <= 16'h8000;  // minimum signed value
            d1_r[i] <= 0;
            d2_r[i] <= 0;
            reciprocal_r[i] <= 0;
            reciprocal_shift_r[i] <= 0;
            phase2_exp2_out_r[i] <= 0;
            phase2_delta_r[i] <= 0;
            exp2_out_r[i] <= 0;
            delta_r[i] <= 0;
        end
    end
    else
    begin
        state_r <= state_w;
        softmax_valid_r <= softmax_valid_w;
        softmax_valid_rr <= softmax_valid_r;
        softmaxed_r <= softmaxed_w;
        raddr_r <= raddr_w;
        n1_cnt_r <= n1_cnt_w;
        n2_cnt_r <= n2_cnt_w;
        start_second_pass_r <= start_second_pass_w;
        start_second_pass_rr <= start_second_pass_r;
        collect_idx_r <= collect_idx_w;
        idx_r <= idx_w;
        i_truncated_r <= i_truncated;
        i_truncated_valid_r <= i_truncated_valid;
        for (i = 0; i < VL; i = i +1)
        begin
            max1_r[i] <= max1_w[i];
            max1_rr[i] <= max1_r[i];
            max2_r[i] <= max2_w[i];
            d1_r[i] <= d1_w[i];
            d2_r[i] <= d2_w[i];
            reciprocal_r[i] <= reciprocal_w[i];
            reciprocal_shift_r[i] <= reciprocal_shift_w[i];
            phase2_exp2_out_r[i] <= phase2_exp2_out_w[i];
            phase2_delta_r[i] <= phase2_delta_w[i];
            exp2_out_r[i] <= exp2_out_w[i];
            delta_r[i] <= delta_w[i];
        end
    end
end

// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // default
    softmax_valid_w = 1'b0;
    softmaxed_w = 0;
    raddr_w = raddr_r;
    n1_cnt_w = n1_cnt_r;
    n2_cnt_w = n2_cnt_r;
    start_second_pass_w = 1'b0;
    collect_idx_w = collect_idx_r;
    idx_w = idx_r;
    for (i = 0; i < VL; i = i +1)
    begin
        mul_w[i] = 0;
        delta_w[i] = 0;
        exp2_addr_w[i] = 0;
        phase2_mul_w[i] = 0;
        phase2_delta_w[i] = 0;
        phase2_exp2_addr_w[i] = 0;
        max1_w[i] = max1_r[i];
        max2_w[i] = max2_r[i];
        d1_w[i] = d1_r[i];
        d2_w[i] = d2_r[i];
        reciprocal_w[i] = reciprocal_r[i];
        reciprocal_shift_w[i] = reciprocal_shift_r[i];
    end

    //----------------------------------------
    // First Pass: from truncate online softmax
    //----------------------------------------
    if (i_truncated_valid)
    begin
        // update m1 counter
        n1_cnt_w = n1_cnt_r + 1;
        if (n1_cnt_r == N -1)
        begin
            n1_cnt_w = 0;
            start_second_pass_w = 1'b1;
        end
    end

    // ------------------------------------------------------------
    // 第一階段pipeline, 根據最新的值決定是否有更大的max, 並且把值打入第一階pipeline
    // ------------------------------------------------------------
    if (i_truncated_valid)
    begin
        // online max and d1 update
        for (i = 0; i < VL; i = i +1)
        begin
            // determine if new max?
            if ($signed(i_truncated[i*16 +:16]) > max1_r[i])
            begin
                // new max
                max1_w[i] = i_truncated[i*16 +:16];
                delta_w[i] = $signed(i_truncated[i*16 +:16]) - max1_r[i];
                exp2_addr_w[i] = delta_w[i][0 +:9];
            end
            else
            begin
                // no new max
                delta_w[i] = max1_r[i] - $signed(i_truncated[i*16 +:16]);
                exp2_addr_w[i] = delta_w[i][0 +:9];
            end
        end
    end

    // ------------------------------------------------------------
    // 下一階段pipeline, 根據上一週期的i_truncated_r 跟 max1_rr 計算d1
    // ------------------------------------------------------------
    if (i_truncated_valid_r)
    begin
        for (i = 0; i < VL; i = i +1)
        begin
            if ($signed(i_truncated_r[i*16 +:16]) > max1_rr[i])
            begin
                // mul_w will be Q10.32
                mul_w[i] = ((d1_r[i] * exp2_out_r[i]) + (1 << (delta_r[i][9 +:7] -1)) )>> delta_r[i][9 +:7];  // Rounding
                d1_w[i] = mul_w[i][42 -1 : 16]; // Q16.10 only take the upper parts
                d1_w[i] = d1_w[i] + 65536; // add 1.0 in Q16.10
            end
            else
            begin
                d1_w[i] = d1_r[i] + ((exp2_out_r[i] + (1 << (delta_r[i][9 +:7] -1)))>> delta_r[i][9 +:7]);
            end
        end
    end

    // store d1 to d2
    if (start_second_pass_rr)
    begin
        for (i = 0; i <VL; i = i +1)
        begin
            d2_w[i] = d1_r[i];
            max2_w[i] = max1_r[i];

            d1_w[i] = 0;
            max1_w[i] = 16'h8000;  // reset for next use
        end
    end

    //--------------------------------------------------------------------------------
    // Second Pass: from buffer
    //--------------------------------------------------------------------------------
    case (state_r)
        IDLE:
        begin
            // do nothing
        end
        COLLECT_RECIPROCAL:
        begin
            idx_w = idx_r + 1;
            if (i_reciprocal_valid)
            begin
                collect_idx_w = collect_idx_r + 1;
                reciprocal_w[collect_idx_r] = i_reciprocal;
                reciprocal_shift_w[collect_idx_r] = i_reciprocal_shift;
                if (collect_idx_r == 4'd15)
                begin
                    collect_idx_w = 0;
                    raddr_w = raddr_r + 1'b1;  // 提早往下
                    idx_w = 0;
                end
            end
        end
        SECOND_PASS:
        begin
            // softmax computation
            softmax_valid_w = 1'b1;
            raddr_w = raddr_r + 1'b1;
            n2_cnt_w = n2_cnt_r + 1;
            if (n2_cnt_r == N -1 +1) // 為了讓valid_delay多一週期
            begin
                n2_cnt_w = 0;
                raddr_w = 0;
                softmax_valid_w = 1'b0;
            end

            for (i = 0; i <VL; i = i +1)
            begin
                phase2_delta_w[i] = max2_r[i] - $signed(i_rdata[i*16 +:16]);
                phase2_exp2_addr_w[i] = phase2_delta_w[i][0 +:9];
                // 切 pipeline stage
                phase2_mul_w[i] = (phase2_exp2_out_r[i] * reciprocal_r[i]);
                phase2_mul_w[i] = (phase2_mul_w[i] + (1 <<(26 - reciprocal_shift_r[i] + phase2_delta_r[i][9 +:7] -1)))
                >> (26 - reciprocal_shift_r[i] + phase2_delta_r[i][9 +:7]);  //rounding

                // 因為如果running sum = 65536, 就是因為max太大, 在第234行就會加上65536, 使得sum只剩65536
                // 所以這邊如果等於max, 就直接輸出1.0
                if (d2_r[i] == 65536 && phase2_delta_r[i] == 0)
                    softmaxed_w[i*16 +:16] = 16'hFFFF; // if equal to max, output 1.0 (saturated)
                else
                    softmaxed_w[i*16 +:16] = phase2_mul_w[i][16 -1 :0];
            end
        end
    endcase
end


endmodule
