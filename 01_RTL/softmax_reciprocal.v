module softmax_reciprocal #(
           parameter LUT_SIZE      = 512
       )(
           input wire               i_clk,
           input wire               i_rst_n,
           input wire [26 -1 :0]    i_data,             // Q10.16 format
           input wire               i_valid,

           output wire [18 -1 :0]   o_reciprocal,       // Q2.16 format
           output wire [4     :0]   o_reciprocal_shift, // 0~25
           output wire              o_valid
       );

// ============================================================
// Registers and Wires
// ============================================================
integer i;
reg [18 -1 :0] reciprocal_r, reciprocal_w;
reg [4     :0] shift_r, shift_w;
reg [26 -1 :0] data_w;
reg valid_r, valid_w;


// =============================================================
// Assignments
// =============================================================
assign o_reciprocal = reciprocal_r;
assign o_reciprocal_shift = shift_r;
assign o_valid = valid_r;

// ============================================================
// Instantiate Reciprocal LUT
// ============================================================
wire [18 -1 :0] lut_data_w; // Q2.16 format
softmax_reciprocal_lut softmax_reciprocal_lut_inst (
                           .i_addr (data_w[24 : 24 - $clog2(LUT_SIZE) + 1]),
                           .o_data (lut_data_w)
                       );

// ============================================================
// Sequential Logic
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        reciprocal_r <= 0;
        shift_r <= 0;
        valid_r <= 1'b0;
    end
    else
    begin
        reciprocal_r <= reciprocal_w;
        shift_r <= shift_w;
        valid_r <= valid_w;
    end
end

// ============================================================
// Next State Logic
// ============================================================


// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // Default
    reciprocal_w = 0;
    shift_w = 5'd26;
    data_w = 0;
    valid_w = 1'b0;

    // --------------------------------------
    // State Machine
    // --------------------------------------
    if (i_valid)
    begin
        // Normalize Input
        // counting leading zeros
        for (i = 0; i < 26; i = i + 1)
        begin
            if (i_data[i])
                shift_w = 5'd25 - i;
        end
        data_w = i_data << shift_w;

        // Lookup Reciprocal from LUT
        reciprocal_w = lut_data_w;
        valid_w = 1'b1;
    end





end
endmodule
