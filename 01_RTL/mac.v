module mac #(parameter VS_int4 = 64,     // Vector Size
             parameter VS_int8 = 32,     // Vector Size
             parameter VL = 16,     // Vector Lanes
             parameter WIDTH_int4 = 4,
             parameter WIDTH_int8 = 8
            )(
           input wire i_clk,
           input wire i_rst_n,

           input wire [1:0] i_mode, // 00:INT4_VSQ, 01:INT4, 10:INT8
           input wire [WIDTH_int4 *VL *VS_int4 -1 :0] i_A,
           input wire [WIDTH_int4 *VS_int4 -1 :0] i_B,
           input wire [8 *VL -1 :0] i_A_scale,
           input wire [8 -1 :0] i_B_scale,

           output wire [22 *VL -1 :0] o_mac
       );


// ============================================================
// Registers and Wires
// ============================================================
integer i, j;
reg [14 *VL -1 :0] prod_int4_w;
reg [21 *VL -1 :0] prod_int8_w;
reg signed [8 -1 :0] temp_prod_int4_w [0: 64-1][0: 16-1], temp_prod_int4_r [0: 64-1][0: 16-1];
reg signed [16 -1 :0] temp_prod_int8_w[0: 32-1][0: 16-1], temp_prod_int8_r[0: 32-1][0: 16-1];
reg [16 *VL -1 :0] scale_w, scale_r;
reg [8 *VL -1 :0] scale_round_w;
reg [22 *VL -1 :0] mac_r, mac_w;

// 使用 MUX 來選擇 B 的不同格式
wire [WIDTH_int4 *VS_int4 -1 :0] i_B_int8;
wire [WIDTH_int4 *VS_int4 -1 :0] i_B_int4;
wire [8 -1 :0] i_B_scale_int4_vsq;
assign i_B_int8 = (i_mode[1] == 1'b1)?  i_B : 0;
assign i_B_int4 = (i_mode[1] == 1'b0)?  i_B : 0;
assign i_B_scale_int4_vsq = (i_mode == 2'b00)? i_B_scale : 0;

// Pipeline Tree Adder for INT4 and INT8 記得有16個vector lanes
reg signed [9  -1 :0] sum_int4_layer0_w [0 : 32 -1][0: 16 -1], sum_int4_layer0_r [0 : 32 -1][0: 16 -1];
reg signed [10 -1 :0] sum_int4_layer1_w [0 : 16 -1][0: 16 -1], sum_int4_layer1_r [0 : 16 -1][0: 16 -1];
reg signed [11 -1 :0] sum_int4_layer2_w [0 : 8  -1][0: 16 -1], sum_int4_layer2_r [0 : 8  -1][0: 16 -1];
reg signed [12 -1 :0] sum_int4_layer3_w [0 : 4  -1][0: 16 -1], sum_int4_layer3_r [0 : 4  -1][0: 16 -1];
reg signed [13 -1 :0] sum_int4_layer4_w [0 : 2  -1][0: 16 -1], sum_int4_layer4_r [0 : 2  -1][0: 16 -1];
reg [8 *VL -1 :0] scale_round_layer_w   [0 : 4],     scale_round_layer_r [0 : 4];

reg signed [17 -1 :0] sum_int8_layer0_w [0 : 16 -1][0: 16 -1], sum_int8_layer0_r [0 : 16 -1][0: 16 -1];
reg signed [18 -1 :0] sum_int8_layer1_w [0 : 8  -1][0: 16 -1], sum_int8_layer1_r [0 : 8  -1][0: 16 -1];
reg signed [19 -1 :0] sum_int8_layer2_w [0 : 4  -1][0: 16 -1], sum_int8_layer2_r [0 : 4  -1][0: 16 -1];
reg signed [20 -1 :0] sum_int8_layer3_w [0 : 2  -1][0: 16 -1], sum_int8_layer3_r [0 : 2  -1][0: 16 -1];
reg signed [21 -1 :0] sum_int8_layer4_w            [0: 16 -1], sum_int8_layer4_r            [0: 16 -1];

// =============================================================
// Assignments
// =============================================================
assign o_mac = mac_r;

// ============================================================
// Sequential Logic 輸出打一層DFF
// ============================================================
always @(posedge i_clk)
begin
    if (!i_rst_n)
    begin
        mac_r <= 0;
        for (j = 0; j < 16; j = j + 1)
        begin
            // int4
            for (i = 0; i < 64; i = i + 1)
                temp_prod_int4_r[i][j] <= 0;
            for (i = 0; i < 32; i = i + 1)
                sum_int4_layer0_r[i][j] <= 0;
            for (i = 0; i < 16; i = i + 1)
                sum_int4_layer1_r[i][j] <= 0;
            for (i = 0; i < 8; i = i + 1)
                sum_int4_layer2_r[i][j] <= 0;
            for (i = 0; i < 4; i = i + 1)
                sum_int4_layer3_r[i][j] <= 0;
            for (i = 0; i < 2; i = i + 1)
                sum_int4_layer4_r[i][j] <= 0;
            // int8
            for (i = 0; i < 32; i = i + 1)
                temp_prod_int8_r[i][j] <= 0;
            for (i = 0; i < 16; i = i + 1)
                sum_int8_layer0_r[i][j] <= 0;
            for (i = 0; i < 8; i = i + 1)
                sum_int8_layer1_r[i][j] <= 0;
            for (i = 0; i < 4; i = i + 1)
                sum_int8_layer2_r[i][j] <= 0;
            for (i = 0; i < 2; i = i + 1)
                sum_int8_layer3_r[i][j] <= 0;
            sum_int8_layer4_r[j] <= 0;

        end
        // int4_scale
        for (i = 0; i < 5; i = i + 1)
            scale_round_layer_r[i] <= 0;
        scale_r <= 0;
    end
    else
    begin
        mac_r <= mac_w;
        for (j = 0; j < 16; j = j + 1)
        begin
            // int4
            for (i = 0; i < 64; i = i + 1)
                temp_prod_int4_r[i][j] <= temp_prod_int4_w[i][j];
            for (i = 0; i < 32; i = i + 1)
                sum_int4_layer0_r[i][j] <= sum_int4_layer0_w[i][j];
            for (i = 0; i < 16; i = i + 1)
                sum_int4_layer1_r[i][j] <= sum_int4_layer1_w[i][j];
            for (i = 0; i < 8; i = i + 1)
                sum_int4_layer2_r[i][j] <= sum_int4_layer2_w[i][j];
            for (i = 0; i < 4; i = i + 1)
                sum_int4_layer3_r[i][j] <= sum_int4_layer3_w[i][j];
            for (i = 0; i < 2; i = i + 1)
                sum_int4_layer4_r[i][j] <= sum_int4_layer4_w[i][j];
            // int8
            for (i = 0; i < 32; i = i + 1)
                temp_prod_int8_r[i][j] <= temp_prod_int8_w[i][j];
            for (i = 0; i < 16; i = i + 1)
                sum_int8_layer0_r[i][j] <= sum_int8_layer0_w[i][j];
            for (i = 0; i < 8; i = i + 1)
                sum_int8_layer1_r[i][j] <= sum_int8_layer1_w[i][j];
            for (i = 0; i < 4; i = i + 1)
                sum_int8_layer2_r[i][j] <= sum_int8_layer2_w[i][j];
            for (i = 0; i < 2; i = i + 1)
                sum_int8_layer3_r[i][j] <= sum_int8_layer3_w[i][j];
            sum_int8_layer4_r[j] <= sum_int8_layer4_w[j];
        end
        for (i = 0; i < 5; i = i + 1)
            scale_round_layer_r[i] <= scale_round_layer_w[i];
        scale_r <= scale_w;
    end
end

// ============================================================
// Combinational Logic
// ============================================================
always @(*)
begin
    // -------------------------------------------
    // 初始化
    // -------------------------------------------
    prod_int4_w = 0;
    prod_int8_w = 0;
    scale_w = 0;
    scale_round_w = 0;
    mac_w = 0;
    for (j = 0; j < 16; j = j + 1)
    begin
        // int4
        for (i = 0; i < 64; i = i + 1)
            temp_prod_int4_w[i][j] = 0;
        for (i = 0; i < 32; i = i + 1)
            sum_int4_layer0_w[i][j] = sum_int4_layer0_r[i][j];
        for (i = 0; i < 16; i = i + 1)
            sum_int4_layer1_w[i][j] = sum_int4_layer1_r[i][j];
        for (i = 0; i < 8; i = i + 1)
            sum_int4_layer2_w[i][j] = sum_int4_layer2_r[i][j];
        for (i = 0; i < 4; i = i + 1)
            sum_int4_layer3_w[i][j] = sum_int4_layer3_r[i][j];
        for (i = 0; i < 2; i = i + 1)
            sum_int4_layer4_w[i][j] = sum_int4_layer4_r[i][j];
        // int8
        for (i = 0; i < 32; i = i + 1)
            temp_prod_int8_w[i][j] = 0;
        for (i = 0; i < 16; i = i + 1)
            sum_int8_layer0_w[i][j] = sum_int8_layer0_r[i][j];
        for (i = 0; i < 8; i = i + 1)
            sum_int8_layer1_w[i][j] = sum_int8_layer1_r[i][j];
        for (i = 0; i < 4; i = i + 1)
            sum_int8_layer2_w[i][j] = sum_int8_layer2_r[i][j];
        for (i = 0; i < 2; i = i + 1)
            sum_int8_layer3_w[i][j] = sum_int8_layer3_r[i][j];
        sum_int8_layer4_w[j] = sum_int8_layer4_r[j];
    end

    for (i = 0; i < 5; i = i + 1)
        scale_round_layer_w[i] = scale_round_layer_r[i];

    // -------------------------------------------
    // INT4 A @ B 計算
    // -------------------------------------------
    for (i = 0; i < VL; i = i + 1)
    begin
        for (j = 0; j < VS_int4; j = j + 1)
        begin
            // 右側都是 signed 才能正確做乘法和加法
            temp_prod_int4_w[j][i] = $signed( i_A[WIDTH_int4 *VS_int4 *i + WIDTH_int4 *j +: WIDTH_int4] ) *
                            $signed( i_B_int4[WIDTH_int4 *j +: WIDTH_int4] );
        end
    end
    for (i = 0; i < VL; i = i + 1)
    begin
        for (j = 0; j < 32; j = j + 1)
            sum_int4_layer0_w[j][i] = temp_prod_int4_r[2*j][i] + temp_prod_int4_r[2*j + 1][i];
        for (j = 0; j < 16; j = j + 1)
            sum_int4_layer1_w[j][i] = sum_int4_layer0_r[2*j][i] + sum_int4_layer0_r[2*j + 1][i];
        for (j = 0; j < 8; j = j + 1)
            sum_int4_layer2_w[j][i] = sum_int4_layer1_r[2*j][i] + sum_int4_layer1_r[2*j + 1][i];
        for (j = 0; j < 4; j = j + 1)
            sum_int4_layer3_w[j][i] = sum_int4_layer2_r[2*j][i] + sum_int4_layer2_r[2*j + 1][i];
        for (j = 0; j < 2; j = j + 1)
            sum_int4_layer4_w[j][i] = sum_int4_layer3_r[2*j][i] + sum_int4_layer3_r[2*j + 1][i];

        prod_int4_w[14*i +: 14] = sum_int4_layer4_r[0][i] + sum_int4_layer4_r[1][i];
    end

    // -------------------------------------------
    // A_scale * B_scale
    // -------------------------------------------
    for (i = 0; i < VL; i = i + 1)
    begin
        scale_w[16*i +: 16] = {8'b0, i_A_scale[8*i +: 8]} * {8'b0, i_B_scale_int4_vsq[8 -1 :0]};
        // Rounding 四捨五入
        // scale_round_w[8*i +: 8] = (scale_w[16*i +: 16] + (1<<7)) >> 8;
        scale_round_layer_w[0][8*i +: 8] = (scale_r[16*i +: 16] + (1<<7)) >> 8;
        scale_round_layer_w[1] = scale_round_layer_r[0];
        scale_round_layer_w[2] = scale_round_layer_r[1];
        scale_round_layer_w[3] = scale_round_layer_r[2];
        scale_round_layer_w[4] = scale_round_layer_r[3];
        scale_round_w          = scale_round_layer_r[4];
    end

    // -------------------------------------------
    // INT8 A @ B 計算
    // -------------------------------------------
    for (i = 0; i < VL; i = i + 1)
    begin
        for (j = 0; j < VS_int8; j = j + 1)
        begin
            // 右側都是 signed 才能正確做乘法和加法
            temp_prod_int8_w[j][i] = $signed( i_A[WIDTH_int8 *VS_int8 *i + WIDTH_int8 *j +: WIDTH_int8] ) *
                            $signed( i_B_int8[WIDTH_int8 *j +: WIDTH_int8] );
            // prod_int8_w[21*i +: 21] = $signed(prod_int8_w[21*i +: 21]) + $signed(temp_prod_int8_w);
        end
    end
    for (i = 0; i < VL; i = i + 1)
    begin
        for (j = 0; j < 16; j = j + 1)
            sum_int8_layer0_w[j][i] = temp_prod_int8_r[2*j][i] + temp_prod_int8_r[2*j + 1][i];
        for (j = 0; j < 8; j = j + 1)
            sum_int8_layer1_w[j][i] = sum_int8_layer0_r[2*j][i] + sum_int8_layer0_r[2*j + 1][i];
        for (j = 0; j < 4; j = j + 1)
            sum_int8_layer2_w[j][i] = sum_int8_layer1_r[2*j][i] + sum_int8_layer1_r[2*j + 1][i];
        for (j = 0; j < 2; j = j + 1)
            sum_int8_layer3_w[j][i] = sum_int8_layer2_r[2*j][i] + sum_int8_layer2_r[2*j + 1][i];

        sum_int8_layer4_w[i] = sum_int8_layer3_r[0][i] + sum_int8_layer3_r[1][i];
        prod_int8_w[21*i +: 21] = sum_int8_layer4_r[i];
    end

    // -------------------------------------------
    // MAC output
    // -------------------------------------------
    for (i = 0; i < VL; i = i + 1)
    begin
        // 右側需要全部都是signed 才能做乘法, 所以 scale_round_w 要擴展成 signed
        case (i_mode)
            2'b00: // INT4_VSQ
                mac_w[22*i +: 22] = $signed(prod_int4_w[14*i +: 14]) * $signed({14'b0, scale_round_w[8*i +: 8]});
            2'b01: // INT4
                mac_w[22*i +: 22] = $signed(prod_int4_w[14*i +: 14]);
            2'b10: // INT8
                mac_w[22*i +: 22] = $signed(prod_int8_w[21*i +: 21]);
        endcase

    end
end

endmodule
