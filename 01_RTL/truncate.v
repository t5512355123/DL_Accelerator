module truncate #(parameter VL = 16     // Vector Lanes
                 )(
           input wire i_clk,
           input wire i_rst_n,
           input wire i_biased_valid,
           input wire [640 -1 :0] i_biased,

           output wire [256 -1 :0] o_truncated,
           output wire o_truncated_valid
       );

// ============================================================
// Registers and Wires
// ============================================================
integer i, j;
reg [256 -1 :0] truncated_r, truncated_w;
reg truncated_valid_r, truncated_valid_w;

// =============================================================
// Assignments
// =============================================================
assign o_truncated = truncated_r;
assign o_truncated_valid = truncated_valid_r;

// ============================================================
// Sequential Logic
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        truncated_r <= 0;
        truncated_valid_r <= 1'b0;
    end
    else
    begin
        truncated_r <= truncated_w;
        truncated_valid_r <= truncated_valid_w;
    end
end

// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // default
    truncated_w = 0;
    truncated_valid_w = 1'b0;

    if (i_biased_valid)
    begin
        truncated_valid_w = 1'b1;
        // Truncate from Q24.16 to Q7.9
        for (i = 0; i < VL; i = i + 1)
        begin
            // saturation
            if ( $signed(i_biased[i*40 +7 +:33]) > 16'sh7FFF ) // positive overflow
                truncated_w[i*16 +:16] = 16'sh7FFF;
            else if ( $signed(i_biased[i*40 +7 +:33]) < 16'sh8000 ) // negative overflow
                truncated_w[i*16 +:16] = -16'sh8000;
            else
                truncated_w[i*16 +:16] = i_biased[i*40 +7 +:16]; // take the upper 16 bits
        end
    end
end

endmodule
