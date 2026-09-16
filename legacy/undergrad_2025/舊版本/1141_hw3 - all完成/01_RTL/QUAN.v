module QUAN #(
           parameter M           = 8,
           parameter N           = 8,
           parameter I_LEN      = 16,
           parameter O_LEN     = 8
       )(
           input clk,
           input rst,
           input [N*I_LEN-1:0] i_row_data,
           input i_valid,

           output o_ready,

           output [N*O_LEN-1:0] o_1D,
           output [I_LEN-1:0] o_scale,
           output [I_LEN-1:0] o_row_min,
           output wire o_valid
       );


//=============================================================
// Registers & Wires
//=============================================================
localparam  READY = 3'd0,
            MAX_MIN = 3'd1,
            SCALE = 3'd2,
            QUANTIZE = 3'd3,
            OUTPUT = 3'd4;
reg [2:0] state_w, state_r;
reg ready_r, ready_w;
reg valid_r, valid_w;
reg [I_LEN-1:0] row_data_w[0:N-1], row_data_r[0:N-1];
reg [I_LEN-1:0] row_min_w, row_min_r;
reg [I_LEN-1:0] row_max_w, row_max_r;
reg [I_LEN-1:0] scale_w, scale_r;
reg [O_LEN-1:0] quantized_w[0:N-1], quantized_r[0:N-1];
reg [7:0] n0_r, n0_w;
reg [40-1:0] temp_w;
integer j;

assign o_ready = ready_r;
assign o_valid = valid_r;
assign o_scale = scale_r;
assign o_row_min = row_min_r;
genvar i;
generate
    for(i=0; i<N; i=i+1)
    begin: OUTPUT_DATA
        assign o_1D[i*O_LEN +: O_LEN] = quantized_r[i];
    end
endgenerate

//=============================================================
// Next State Logic
//=============================================================
always @(*)
begin
    state_w = state_r;
    case(state_r)
        READY:
        begin
            if(i_valid)
                state_w = MAX_MIN;
        end
        MAX_MIN:
        begin
            if (n0_r == N-1)
                state_w = SCALE;
        end
        SCALE:
        begin
            state_w = QUANTIZE;
        end
        QUANTIZE:
        begin
            if (n0_r == N-1)
                state_w = READY;
        end
    endcase
end
//=============================================================
// Sequential Logic
//=============================================================
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        state_r <= READY;
        ready_r <= 1'b1;
        valid_r <= 1'b0;
        n0_r <= 8'd0;
        row_min_r <= {I_LEN{1'b1}};
        row_max_r <= {I_LEN{1'b0}};
        scale_r <= {I_LEN{1'b0}};
        for (j = 0; j < N; j = j + 1)
        begin
            row_data_r[j] <= {I_LEN{1'b0}};
            quantized_r[j] <= {O_LEN{1'b0}};
        end
    end
    else
    begin
        state_r <= state_w;
        ready_r <= ready_w;
        valid_r <= valid_w;
        n0_r <= n0_w;
        row_min_r <= row_min_w;
        row_max_r <= row_max_w;
        scale_r <= scale_w;
        for (j = 0; j < N; j = j + 1)
        begin
            row_data_r[j] <= row_data_w[j];
            quantized_r[j] <= quantized_w[j];
        end
    end
end

//=============================================================
// Combinational Logic
//=============================================================
always @(*)
begin
    //-----------------
    // Default Assignments
    //-----------------
    ready_w = 1'b0;
    valid_w = 1'b0;
    n0_w = n0_r;
    row_min_w = row_min_r;
    row_max_w = row_max_r;
    scale_w = scale_r;
    for (j = 0; j < N; j = j + 1)
    begin
        row_data_w[j] = row_data_r[j];
        quantized_w[j] = quantized_r[j];
    end
    temp_w = 40'd0;

    //-----------------
    // State Operations
    //-----------------
    case (state_r)
        READY:
        begin
            ready_w = 1'b1;
            if (i_valid)
            begin
                // 讀取輸入資料
                for (j = 0; j < N; j = j + 1)
                    row_data_w[j] = i_row_data[j*I_LEN +: I_LEN];
                ready_w = 1'b0;
            end

            //復位
            n0_w = 8'd0;
            row_min_w = {I_LEN{1'b1}};
            row_max_w = {I_LEN{1'b0}};
            scale_w = {I_LEN{1'b0}};
            for (j = 0; j < N; j = j + 1)
                quantized_w[j] = {O_LEN{1'b0}};
        end
        MAX_MIN:
        begin
            // 計算row_min與row_max
            if (row_data_r[n0_r] < row_min_r)
                row_min_w = row_data_r[n0_r];
            if (row_data_r[n0_r] > row_max_r)
                row_max_w = row_data_r[n0_r];

            // 計數
            if (n0_r == N-1)
                n0_w = 8'd0;
            else
                n0_w = n0_r + 1;
        end
        SCALE:
        begin
            temp_w = (((row_max_w - row_min_w) * 16'd257)) >> 16;
            scale_w = temp_w[15:0];
        end
        QUANTIZE:
        begin
            temp_w =((row_data_r[n0_r] - row_min_w) * inv_Newton(scale_w)+ (1<<23)) >> 24;
            if (temp_w > 255)
                quantized_w[n0_r] = 8'd255;
            else if (temp_w < 0)
                quantized_w[n0_r] = 8'd0;
            else
                quantized_w[n0_r] = temp_w[7:0];

            // 計數
            if (n0_r == N-1)
            begin
                n0_w = 8'd0;
                valid_w = 1'b1; // 全部量化完成，輸出valid
            end
            else
                n0_w = n0_r + 1;
        end
    endcase

end


function [23:0] LUT_128word;  // Q0.24
    input [6:0] in;
    reg [23:0] inv_lut[0:127];
    begin
        inv_lut[  0] = 24'd   65282; // 1/256.996 ≈ 0.003891
        inv_lut[  1] = 24'd   21817; // 1/768.988 ≈ 0.001300
        inv_lut[  2] = 24'd   13097; // 1/1280.980 ≈ 0.000781
        inv_lut[  3] = 24'd    9357; // 1/1792.973 ≈ 0.000558
        inv_lut[  4] = 24'd    7279; // 1/2304.965 ≈ 0.000434
        inv_lut[  5] = 24'd    5956; // 1/2816.957 ≈ 0.000355
        inv_lut[  6] = 24'd    5040; // 1/3328.949 ≈ 0.000300
        inv_lut[  7] = 24'd    4368; // 1/3840.941 ≈ 0.000260
        inv_lut[  8] = 24'd    3854; // 1/4352.934 ≈ 0.000230
        inv_lut[  9] = 24'd    3449; // 1/4864.926 ≈ 0.000206
        inv_lut[ 10] = 24'd    3120; // 1/5376.918 ≈ 0.000186
        inv_lut[ 11] = 24'd    2849; // 1/5888.910 ≈ 0.000170
        inv_lut[ 12] = 24'd    2621; // 1/6400.902 ≈ 0.000156
        inv_lut[ 13] = 24'd    2427; // 1/6912.895 ≈ 0.000145
        inv_lut[ 14] = 24'd    2260; // 1/7424.887 ≈ 0.000135
        inv_lut[ 15] = 24'd    2114; // 1/7936.879 ≈ 0.000126
        inv_lut[ 16] = 24'd    1986; // 1/8448.871 ≈ 0.000118
        inv_lut[ 17] = 24'd    1872; // 1/8960.863 ≈ 0.000112
        inv_lut[ 18] = 24'd    1771; // 1/9472.855 ≈ 0.000106
        inv_lut[ 19] = 24'd    1680; // 1/9984.848 ≈ 0.000100
        inv_lut[ 20] = 24'd    1598; // 1/10496.840 ≈ 0.000095
        inv_lut[ 21] = 24'd    1524; // 1/11008.832 ≈ 0.000091
        inv_lut[ 22] = 24'd    1456; // 1/11520.824 ≈ 0.000087
        inv_lut[ 23] = 24'd    1394; // 1/12032.816 ≈ 0.000083
        inv_lut[ 24] = 24'd    1337; // 1/12544.809 ≈ 0.000080
        inv_lut[ 25] = 24'd    1285; // 1/13056.801 ≈ 0.000077
        inv_lut[ 26] = 24'd    1236; // 1/13568.793 ≈ 0.000074
        inv_lut[ 27] = 24'd    1191; // 1/14080.785 ≈ 0.000071
        inv_lut[ 28] = 24'd    1150; // 1/14592.777 ≈ 0.000069
        inv_lut[ 29] = 24'd    1111; // 1/15104.770 ≈ 0.000066
        inv_lut[ 30] = 24'd    1074; // 1/15616.762 ≈ 0.000064
        inv_lut[ 31] = 24'd    1040; // 1/16128.754 ≈ 0.000062
        inv_lut[ 32] = 24'd    1008; // 1/16640.746 ≈ 0.000060
        inv_lut[ 33] = 24'd     978; // 1/17152.738 ≈ 0.000058
        inv_lut[ 34] = 24'd     950; // 1/17664.730 ≈ 0.000057
        inv_lut[ 35] = 24'd     923; // 1/18176.723 ≈ 0.000055
        inv_lut[ 36] = 24'd     898; // 1/18688.715 ≈ 0.000054
        inv_lut[ 37] = 24'd     874; // 1/19200.707 ≈ 0.000052
        inv_lut[ 38] = 24'd     851; // 1/19712.699 ≈ 0.000051
        inv_lut[ 39] = 24'd     830; // 1/20224.691 ≈ 0.000049
        inv_lut[ 40] = 24'd     809; // 1/20736.684 ≈ 0.000048
        inv_lut[ 41] = 24'd     790; // 1/21248.676 ≈ 0.000047
        inv_lut[ 42] = 24'd     771; // 1/21760.668 ≈ 0.000046
        inv_lut[ 43] = 24'd     753; // 1/22272.660 ≈ 0.000045
        inv_lut[ 44] = 24'd     736; // 1/22784.652 ≈ 0.000044
        inv_lut[ 45] = 24'd     720; // 1/23296.645 ≈ 0.000043
        inv_lut[ 46] = 24'd     705; // 1/23808.637 ≈ 0.000042
        inv_lut[ 47] = 24'd     690; // 1/24320.629 ≈ 0.000041
        inv_lut[ 48] = 24'd     676; // 1/24832.621 ≈ 0.000040
        inv_lut[ 49] = 24'd     662; // 1/25344.613 ≈ 0.000039
        inv_lut[ 50] = 24'd     649; // 1/25856.605 ≈ 0.000039
        inv_lut[ 51] = 24'd     636; // 1/26368.598 ≈ 0.000038
        inv_lut[ 52] = 24'd     624; // 1/26880.590 ≈ 0.000037
        inv_lut[ 53] = 24'd     612; // 1/27392.582 ≈ 0.000037
        inv_lut[ 54] = 24'd     601; // 1/27904.574 ≈ 0.000036
        inv_lut[ 55] = 24'd     590; // 1/28416.566 ≈ 0.000035
        inv_lut[ 56] = 24'd     580; // 1/28928.559 ≈ 0.000035
        inv_lut[ 57] = 24'd     570; // 1/29440.551 ≈ 0.000034
        inv_lut[ 58] = 24'd     560; // 1/29952.543 ≈ 0.000033
        inv_lut[ 59] = 24'd     551; // 1/30464.535 ≈ 0.000033
        inv_lut[ 60] = 24'd     542; // 1/30976.527 ≈ 0.000032
        inv_lut[ 61] = 24'd     533; // 1/31488.520 ≈ 0.000032
        inv_lut[ 62] = 24'd     524; // 1/32000.512 ≈ 0.000031
        inv_lut[ 63] = 24'd     516; // 1/32512.504 ≈ 0.000031
        inv_lut[ 64] = 24'd     508; // 1/33024.496 ≈ 0.000030
        inv_lut[ 65] = 24'd     500; // 1/33536.488 ≈ 0.000030
        inv_lut[ 66] = 24'd     493; // 1/34048.480 ≈ 0.000029
        inv_lut[ 67] = 24'd     485; // 1/34560.473 ≈ 0.000029
        inv_lut[ 68] = 24'd     478; // 1/35072.465 ≈ 0.000029
        inv_lut[ 69] = 24'd     471; // 1/35584.457 ≈ 0.000028
        inv_lut[ 70] = 24'd     465; // 1/36096.449 ≈ 0.000028
        inv_lut[ 71] = 24'd     458; // 1/36608.441 ≈ 0.000027
        inv_lut[ 72] = 24'd     452; // 1/37120.434 ≈ 0.000027
        inv_lut[ 73] = 24'd     446; // 1/37632.426 ≈ 0.000027
        inv_lut[ 74] = 24'd     440; // 1/38144.418 ≈ 0.000026
        inv_lut[ 75] = 24'd     434; // 1/38656.410 ≈ 0.000026
        inv_lut[ 76] = 24'd     428; // 1/39168.402 ≈ 0.000026
        inv_lut[ 77] = 24'd     423; // 1/39680.395 ≈ 0.000025
        inv_lut[ 78] = 24'd     417; // 1/40192.387 ≈ 0.000025
        inv_lut[ 79] = 24'd     412; // 1/40704.379 ≈ 0.000025
        inv_lut[ 80] = 24'd     407; // 1/41216.371 ≈ 0.000024
        inv_lut[ 81] = 24'd     402; // 1/41728.363 ≈ 0.000024
        inv_lut[ 82] = 24'd     397; // 1/42240.355 ≈ 0.000024
        inv_lut[ 83] = 24'd     392; // 1/42752.348 ≈ 0.000023
        inv_lut[ 84] = 24'd     388; // 1/43264.340 ≈ 0.000023
        inv_lut[ 85] = 24'd     383; // 1/43776.332 ≈ 0.000023
        inv_lut[ 86] = 24'd     379; // 1/44288.324 ≈ 0.000023
        inv_lut[ 87] = 24'd     374; // 1/44800.316 ≈ 0.000022
        inv_lut[ 88] = 24'd     370; // 1/45312.309 ≈ 0.000022
        inv_lut[ 89] = 24'd     366; // 1/45824.301 ≈ 0.000022
        inv_lut[ 90] = 24'd     362; // 1/46336.293 ≈ 0.000022
        inv_lut[ 91] = 24'd     358; // 1/46848.285 ≈ 0.000021
        inv_lut[ 92] = 24'd     354; // 1/47360.277 ≈ 0.000021
        inv_lut[ 93] = 24'd     350; // 1/47872.270 ≈ 0.000021
        inv_lut[ 94] = 24'd     347; // 1/48384.262 ≈ 0.000021
        inv_lut[ 95] = 24'd     343; // 1/48896.254 ≈ 0.000020
        inv_lut[ 96] = 24'd     340; // 1/49408.246 ≈ 0.000020
        inv_lut[ 97] = 24'd     336; // 1/49920.238 ≈ 0.000020
        inv_lut[ 98] = 24'd     333; // 1/50432.230 ≈ 0.000020
        inv_lut[ 99] = 24'd     329; // 1/50944.223 ≈ 0.000020
        inv_lut[100] = 24'd     326; // 1/51456.215 ≈ 0.000019
        inv_lut[101] = 24'd     323; // 1/51968.207 ≈ 0.000019
        inv_lut[102] = 24'd     320; // 1/52480.199 ≈ 0.000019
        inv_lut[103] = 24'd     317; // 1/52992.191 ≈ 0.000019
        inv_lut[104] = 24'd     314; // 1/53504.184 ≈ 0.000019
        inv_lut[105] = 24'd     311; // 1/54016.176 ≈ 0.000019
        inv_lut[106] = 24'd     308; // 1/54528.168 ≈ 0.000018
        inv_lut[107] = 24'd     305; // 1/55040.160 ≈ 0.000018
        inv_lut[108] = 24'd     302; // 1/55552.152 ≈ 0.000018
        inv_lut[109] = 24'd     299; // 1/56064.145 ≈ 0.000018
        inv_lut[110] = 24'd     297; // 1/56576.137 ≈ 0.000018
        inv_lut[111] = 24'd     294; // 1/57088.129 ≈ 0.000018
        inv_lut[112] = 24'd     291; // 1/57600.121 ≈ 0.000017
        inv_lut[113] = 24'd     289; // 1/58112.113 ≈ 0.000017
        inv_lut[114] = 24'd     286; // 1/58624.105 ≈ 0.000017
        inv_lut[115] = 24'd     284; // 1/59136.098 ≈ 0.000017
        inv_lut[116] = 24'd     281; // 1/59648.090 ≈ 0.000017
        inv_lut[117] = 24'd     279; // 1/60160.082 ≈ 0.000017
        inv_lut[118] = 24'd     277; // 1/60672.074 ≈ 0.000016
        inv_lut[119] = 24'd     274; // 1/61184.066 ≈ 0.000016
        inv_lut[120] = 24'd     272; // 1/61696.059 ≈ 0.000016
        inv_lut[121] = 24'd     270; // 1/62208.051 ≈ 0.000016
        inv_lut[122] = 24'd     267; // 1/62720.043 ≈ 0.000016
        inv_lut[123] = 24'd     265; // 1/63232.035 ≈ 0.000016
        inv_lut[124] = 24'd     263; // 1/63744.027 ≈ 0.000016
        inv_lut[125] = 24'd     261; // 1/64256.020 ≈ 0.000016
        inv_lut[126] = 24'd     259; // 1/64768.012 ≈ 0.000015
        inv_lut[127] = 24'd     257; // 1/65280.004 ≈ 0.000015
        LUT_128word = inv_lut[in];
    end
endfunction

function [23:0] inv_Newton;  // Q0.24 output
    input [15:0] in;         // Q16.0 input
    parameter iter = 10;      // 迭代次數

    reg [23:0] x;            // Q0.24
    reg [23:0] next_x;       // Q0.24
    reg [40:0] mult_temp;    // Q16.24

    integer i;
    begin
        // 初始值：查表
        x = LUT_128word(in[15:9]);

        // Newton iteration loop
        for (i = 0; i < iter; i = i + 1)
        begin
            mult_temp = in * x;   // Q16.24
            next_x = (x * ((2 << 24) - mult_temp)) >> 24; // Q0.24
            x = next_x;
        end

        inv_Newton = x;   // Output Q0.24
    end
endfunction

endmodule

