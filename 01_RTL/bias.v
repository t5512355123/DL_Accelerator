module bias #(parameter VL = 16     // Vector Lanes
             )(
           input wire i_clk,
           input wire i_rst_n,
           input wire i_need_relu,

           input wire [640 -1 :0] i_scale,
           input wire i_scale_valid,

           input wire [8 -1 :0] i_bias,
           output wire [640 -1 :0] o_biased,
           output wire o_biased_valid
       );

// ============================================================
// Registers and Wires
// ============================================================
integer i, j;
reg [640 -1 :0] biased_r, biased_w;
reg biased_valid_r, biased_valid_w;

// =============================================================
// Assignments
// =============================================================
assign o_biased = biased_r;
assign o_biased_valid = biased_valid_r;

// ============================================================
// Sequential Logic
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        biased_r <= 0;
        biased_valid_r <= 1'b0;
    end
    else
    begin
        biased_r <= biased_w;
        biased_valid_r <= biased_valid_w;
    end
end

// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // default
    biased_w = 0;
    biased_valid_w = 1'b0;


    if (i_scale_valid)
    begin
        biased_valid_w = 1'b1;
        for (i = 0; i < VL; i = i + 1)
        begin
            // signed Q24.16 = signed Q24.16 + signed Q3.5
            biased_w[i*40 +: 40] = $signed(i_scale[i*40 +: 40]) + $signed({{21{i_bias[7]}}, i_bias, 11'b0});

            // ReLU
            if (i_need_relu && (biased_w[39 + i*40] == 1'b1))
                biased_w[i*40 +: 40] = 40'b0;
        end

    end
end

endmodule
