module quantize #(
           parameter VS_int4 = 64,     // Vector Size
           parameter GLOBAL_MAX = 64
       )(
           input wire i_clk,
           input wire i_rst_n,
           input wire [1:0] i_mode, // 00:INT4_VSQ, 01:INT4, 10:INT8

           // communicate with vector max module
           input wire i_vectormax_valid,
           input wire [16 -1 :0] i_vectormax,

           // communicate with reciprocal module
           input wire i_reciprocal_valid,
           input wire [18 -1 :0] i_reciprocal,
           input wire [4     :0] i_reciprocal_shift,

           // communicate with buffer
           output wire  [6 -1 :0 ] o_r_addr,
           input wire   [16 *16 -1 :0] i_r_data,

           // communicate with  ppu
           output wire o_scale_factor_valid,
           output wire [8 -1 :0] o_scale_factor,    // for int4_vsq to calculate int8 scale factor
           output wire o_quantized_valid,
           output wire [8* 16 -1 :0] o_quantized    // 16 lanes of 8 bit 因為可能是INT4或INT8
       );

// ============================================================
// Registers and Wires
// ============================================================
localparam COLLECT_RECIPROCAL = 1'b0;
localparam QUANTIZE_DATA     = 1'b1;

integer i;
reg state_r, state_w;
reg quantized_valid_r, quantized_valid_w;
reg [8 *16 -1 :0]  quantized_r, quantized_w;
reg [6 -1 :0] r_addr_r, r_addr_w;
reg addr_delay_r, addr_delay_w;
reg [18 -1 :0] reciprocal_r [0 :15],   reciprocal_w [0 :15];
reg [4 :0]  shift_r [0 :15],        shift_w [0 :15];
reg [3 :0]  idx_w, idx_r;
reg signed [37 -1 :0] mult_result_w [0 :15];
reg scale_factor_valid_r, scale_factor_valid_w;
reg [8 -1 :0] scale_factor_r, scale_factor_w;
reg [24 -1 +1:0] scale_mul_w;

// =============================================================
// Assignments
// =============================================================
assign o_quantized_valid = quantized_valid_r;
assign o_quantized = quantized_r;
assign o_r_addr = r_addr_r;
assign o_scale_factor_valid = scale_factor_valid_r;
assign o_scale_factor = scale_factor_r;

// ============================================================
// Sequential Logic
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        state_r <= COLLECT_RECIPROCAL;
        quantized_r <= 0;
        quantized_valid_r <= 1'b0;
        r_addr_r <= 0;
        idx_r <= 0;
        addr_delay_r <= 1'b0;
        scale_factor_valid_r <= 1'b0;
        scale_factor_r <= 0;
        for (i = 0; i < 16; i = i + 1)
        begin
            reciprocal_r[i] <= 0;
            shift_r[i] <= 0;
        end
    end
    else
    begin
        state_r <= state_w;
        quantized_r <= quantized_w;
        quantized_valid_r <= quantized_valid_w;
        r_addr_r <= r_addr_w;
        idx_r <= idx_w;
        addr_delay_r <= addr_delay_w;
        scale_factor_valid_r <= scale_factor_valid_w;
        scale_factor_r <= scale_factor_w;
        for (i = 0; i < 16; i = i + 1)
        begin
            reciprocal_r[i] <= reciprocal_w[i];
            shift_r[i] <= shift_w[i];
        end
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
        COLLECT_RECIPROCAL:
        begin
            if (idx_r == 16 -1 && i_reciprocal_valid)
            begin
                state_w = QUANTIZE_DATA;
            end
        end
        QUANTIZE_DATA:
        begin
            if (addr_delay_r) //會晚一個cycle
            begin
                state_w = COLLECT_RECIPROCAL;
            end
        end
    endcase
end

// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // default
    scale_factor_valid_w = 1'b0;
    scale_factor_w = 0;
    quantized_w = 0;
    quantized_valid_w = 1'b0;
    r_addr_w = r_addr_r;
    idx_w = idx_r;
    addr_delay_w = 1'b0;
    scale_mul_w = 0;
    for (i = 0; i < 16; i = i + 1)
    begin
        reciprocal_w[i] = reciprocal_r[i];
        shift_w[i] = shift_r[i];
        mult_result_w[i] = 0;
    end

    // -----------------------------------------
    // state machine
    // -----------------------------------------
    case (state_r)
        COLLECT_RECIPROCAL:
        begin
            if (i_reciprocal_valid)
            begin
                idx_w = idx_r + 1;
                reciprocal_w[idx_r] = i_reciprocal;
                shift_w[idx_r] = i_reciprocal_shift;

                //提早往下
                if (idx_r == 4'd15)
                    r_addr_w = r_addr_r + 1'b1;
            end
        end
        QUANTIZE_DATA:
        begin
            // quantize
            quantized_valid_w = 1'b1;
            case (i_mode)
                2'b00: // INT4_VSQ
                begin
                    for (i = 0; i < 16; i = i + 1)
                    begin
                        mult_result_w[i] = $signed(i_r_data[i*16 +:16]) * $signed({1'b0, reciprocal_r[i]}) * 7;
                        mult_result_w[i] = mult_result_w[i] + (1 << (32 - shift_r[i] - 1)); // rounding
                        quantized_w[i*4 +:4] = mult_result_w[i] >>> (32 - shift_r[i]);
                    end
                end
                2'b01: // INT4
                begin
                    for (i = 0; i < 16; i = i + 1)
                    begin
                        mult_result_w[i] = $signed(i_r_data[i*16 +:16]) * 7;
                        mult_result_w[i] = mult_result_w[i] + (1 << $clog2(GLOBAL_MAX) -1 +9); // rounding
                        mult_result_w[i] = mult_result_w[i] >>> $clog2(GLOBAL_MAX);
                        quantized_w[i*4 +:4] = mult_result_w[i][9 +:4];
                    end
                end
                2'b10: // INT8
                begin
                    for (i = 0; i < 16; i = i + 1)
                    begin
                        mult_result_w[i] = $signed(i_r_data[i*16 +:16]) * 127;
                        mult_result_w[i] = mult_result_w[i] + (1 << $clog2(GLOBAL_MAX) -1 +9); // rounding
                        mult_result_w[i] = mult_result_w[i] >>> $clog2(GLOBAL_MAX);
                        quantized_w[i*8 +:8] = mult_result_w[i][9 +:8];
                    end
                end
            endcase

            // update r_addr
            r_addr_w = r_addr_r + 1'b1;
            if (r_addr_r == VS_int4 -1 || addr_delay_r)
            begin
                r_addr_w = 0;
                addr_delay_w = 1'b1;
            end
        end
    endcase

    // ------------------------------------------
    // calculate int4_vsq scale factor int8
    // ------------------------------------------
    if (i_vectormax_valid)
    begin
        scale_factor_valid_w = 1'b1;
        // 因為GLOBAL_MAX 是定死的, 所以直接shift就好
        // i_vectormax 是 Q7.9
        scale_mul_w = (i_vectormax * 8'd255) + (1 << ($clog2(GLOBAL_MAX) -1 +9)); // rounding
        scale_factor_w = scale_mul_w >> ($clog2(GLOBAL_MAX) + 9);
    end
end
endmodule
