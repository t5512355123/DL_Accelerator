module SOFTMAX #(
           parameter M           = 4,
           parameter N           = 4,
           parameter I_LEN      = 8,
           parameter O_LEN     = 8,
           parameter CHUNK = 2
       )(
           input clk,
           input rst,
           input [M*N*I_LEN-1:0] i_1D,
           input i_valid,

           output reg [M*N*O_LEN-1:0] o_1D,
           output wire o_valid
       );

reg [I_LEN-1:0] i_2D [0: M-1][0: N-1]; // 輸入重塑為2D陣列
reg [I_LEN-1:0] row_max_w, row_max_r; // 每一row的最大值, 會隨時更新

reg [O_LEN:0] sum_exp_w, sum_exp_r; // exp的總和
reg [O_LEN-1:0] diff_w; // 每個值跟max的差值

reg [O_LEN-1:0] o_2D_w [0: M-1][0: N-1]; // 輸出的2D陣列, 會先暫存exp,  接著再經過除法!!
reg [O_LEN-1:0] o_2D_r [0: M-1][0: N-1]; // 輸出的2D陣列, 會先暫存exp,  接著再經過除法!!

reg o_valid_w, o_valid_r;
reg [6:0] m0_w, m0_r;
reg [6:0] n0_w, n0_r;

assign o_valid = o_valid_r;

integer i, j;
always @(*)
begin
    //--------------------------------------------------
    // Step 0: Reshape 1D input to 2D array
    //--------------------------------------------------
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            i_2D[i][j] = i_1D[(i*N + j +1)*I_LEN -1 -: I_LEN];
    //--------------------------------------------------
    // default values
    //--------------------------------------------------
    o_valid_w = o_valid_r;
    m0_w = m0_r;
    n0_w = n0_r;
    row_max_w = row_max_r;
    sum_exp_w = sum_exp_r;
    for (i = 0; i < M; i = i + 1)
        for (j = 0; j < N; j = j + 1)
            o_2D_w[i][j] = o_2D_r[i][j];

    //--------------------------------------------------
    //
    //--------------------------------------------------
    if (m0_r == M)
    begin
        o_valid_w = 1'b1; // 全部計算完畢，輸出有效
        //--------------------------------------------------
        //  Reshape 2D output to 1D
        //--------------------------------------------------
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                o_1D[(i*N + j +1)*O_LEN -1 -: O_LEN] = o_2D_r[i][j];
    end
    else
    begin
        if (i_valid)
        begin
            if (n0_r < N)
            begin
                //----------------
                //找 chunk 內的最大值
                //---------------
                for (i = 0; i < CHUNK; i = i + 1)
                begin
                    if (i_2D[m0_r][n0_r + i] > row_max_w)
                        row_max_w = i_2D[m0_r][n0_r + i];
                end

                //----------------
                // 比較目前 chunk 最大值 和 目前 row 最大值 有沒有更大
                //---------------
                if (row_max_w > row_max_r) //找到更大值
                begin
                    row_max_w = row_max_w;
                    //----------------
                    // 更新之前chuck 的 exp
                    //---------------
                    for (i = 0; i < N; i = i + 1)
                    begin
                        if (i < n0_r)
                        begin
                            diff_w = row_max_w - row_max_r; // 用新的 max 減掉舊的 max
                            // 位移
                            o_2D_w[m0_r][i] = (o_2D_r[m0_r][i] >> diff_w);
                        end
                    end
                    //----------------
                    // 計算現在 chunk 的 exp
                    //---------------
                    for (i = 0; i < CHUNK; i = i + 1)
                    begin
                        diff_w = row_max_w - i_2D[m0_r][n0_r + i];
                        // 位移
                        o_2D_w[m0_r][n0_r + i] = (diff_w > 7) ? 8'b0 : (8'b1000_0000 >> diff_w);
                    end
                    //----------------
                    // 計算 sum
                    //---------------
                    sum_exp_w = sum_exp_r >> (row_max_w - row_max_r); // 更新之前累積的 sum
                    for (i= 0; i < CHUNK; i = i + 1)
                        sum_exp_w = sum_exp_w + o_2D_w[m0_r][n0_r + i]; //累加 chunk 的 exp
                end
                else
                begin
                    row_max_w = row_max_r;
                    //----------------
                    // 計算現在 chunk 的 exp
                    //---------------
                    for (i = 0; i < CHUNK; i = i + 1)
                    begin
                        diff_w = row_max_w - i_2D[m0_r][n0_r + i];
                        // 位移
                        o_2D_w[m0_r][n0_r + i] = (diff_w > 7) ? 8'b0 : (8'b1000_0000 >> diff_w);
                    end
                    //----------------
                    // 計算 sum
                    //---------------
                    sum_exp_w = sum_exp_r;
                    for (i= 0; i < CHUNK; i = i + 1)
                        sum_exp_w = sum_exp_w + o_2D_w[m0_r][n0_r + i]; //累加 chunk 的 exp
                end

                //----------------
                //更新 index
                //---------------
                n0_w = n0_r + CHUNK;
            end
            else // 進行除法運算
            begin
                //----------------
                // 計算 softmax 輸出
                //---------------
                for (i = 0; i < N; i = i + 1)
                begin
                    // 除法計算 softmax
                    // 加上「除法前加上一半除數」的方法來模擬四捨五入
                    // o_2D_w[m0_r][i] = (sum_exp_r == 0) ? 0 : ((o_2D_r[m0_r][i] * 256) + (sum_exp_r >> 1)) / sum_exp_r;
                    o_2D_w[m0_r][i] = (sum_exp_r == 0) ? 0 : (o_2D_r[m0_r][i] * inv_lut_func(sum_exp_r) +( 1<<7)) >> 8; // 使用乘以倒數的方式進行除法
                end

                //----------------
                //更新 index
                //---------------
                m0_w = m0_r + 1;
                n0_w = 0;
                row_max_w = 0;
                sum_exp_w = 0;
            end
        end
    end
end


//--------------------------------------------------
// Sequential Logic
//--------------------------------------------------
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        o_valid_r <= 1'b0;
        m0_r <= 0;
        n0_r <= 0;
        row_max_r <= 0;
        sum_exp_r <= 0;
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                o_2D_r[i][j] <= 0;
    end
    else
    begin
        o_valid_r <= o_valid_w;
        m0_r <= m0_w;
        n0_r <= n0_w;
        row_max_r <= row_max_w;
        sum_exp_r <= sum_exp_w;
        for (i = 0; i < M; i = i + 1)
            for (j = 0; j < N; j = j + 1)
                o_2D_r[i][j] <= o_2D_w[i][j];
    end
end


function [15:0] inv_lut_func;  // Q0.16 output
    input [8:0] in;
    reg [15:0] inv_lut [0:511];
    begin
        inv_lut[  0] = 16'd0;
        inv_lut[  1] = 16'd65535;
        inv_lut[  2] = 16'd32768;
        inv_lut[  3] = 16'd21845;
        inv_lut[  4] = 16'd16384;
        inv_lut[  5] = 16'd13107;
        inv_lut[  6] = 16'd10923;
        inv_lut[  7] = 16'd9362;
        inv_lut[  8] = 16'd8192;
        inv_lut[  9] = 16'd7282;
        inv_lut[ 10] = 16'd6554;
        inv_lut[ 11] = 16'd5958;
        inv_lut[ 12] = 16'd5461;
        inv_lut[ 13] = 16'd5041;
        inv_lut[ 14] = 16'd4681;
        inv_lut[ 15] = 16'd4369;
        inv_lut[ 16] = 16'd4096;
        inv_lut[ 17] = 16'd3855;
        inv_lut[ 18] = 16'd3641;
        inv_lut[ 19] = 16'd3449;
        inv_lut[ 20] = 16'd3277;
        inv_lut[ 21] = 16'd3121;
        inv_lut[ 22] = 16'd2979;
        inv_lut[ 23] = 16'd2849;
        inv_lut[ 24] = 16'd2731;
        inv_lut[ 25] = 16'd2621;
        inv_lut[ 26] = 16'd2521;
        inv_lut[ 27] = 16'd2427;
        inv_lut[ 28] = 16'd2341;
        inv_lut[ 29] = 16'd2260;
        inv_lut[ 30] = 16'd2185;
        inv_lut[ 31] = 16'd2114;
        inv_lut[ 32] = 16'd2048;
        inv_lut[ 33] = 16'd1986;
        inv_lut[ 34] = 16'd1928;
        inv_lut[ 35] = 16'd1872;
        inv_lut[ 36] = 16'd1820;
        inv_lut[ 37] = 16'd1771;
        inv_lut[ 38] = 16'd1725;
        inv_lut[ 39] = 16'd1680;
        inv_lut[ 40] = 16'd1638;
        inv_lut[ 41] = 16'd1598;
        inv_lut[ 42] = 16'd1560;
        inv_lut[ 43] = 16'd1524;
        inv_lut[ 44] = 16'd1489;
        inv_lut[ 45] = 16'd1456;
        inv_lut[ 46] = 16'd1425;
        inv_lut[ 47] = 16'd1394;
        inv_lut[ 48] = 16'd1365;
        inv_lut[ 49] = 16'd1337;
        inv_lut[ 50] = 16'd1311;
        inv_lut[ 51] = 16'd1285;
        inv_lut[ 52] = 16'd1260;
        inv_lut[ 53] = 16'd1237;
        inv_lut[ 54] = 16'd1214;
        inv_lut[ 55] = 16'd1192;
        inv_lut[ 56] = 16'd1170;
        inv_lut[ 57] = 16'd1150;
        inv_lut[ 58] = 16'd1130;
        inv_lut[ 59] = 16'd1111;
        inv_lut[ 60] = 16'd1092;
        inv_lut[ 61] = 16'd1074;
        inv_lut[ 62] = 16'd1057;
        inv_lut[ 63] = 16'd1040;
        inv_lut[ 64] = 16'd1024;
        inv_lut[ 65] = 16'd1008;
        inv_lut[ 66] = 16'd993;
        inv_lut[ 67] = 16'd978;
        inv_lut[ 68] = 16'd964;
        inv_lut[ 69] = 16'd950;
        inv_lut[ 70] = 16'd936;
        inv_lut[ 71] = 16'd923;
        inv_lut[ 72] = 16'd910;
        inv_lut[ 73] = 16'd898;
        inv_lut[ 74] = 16'd886;
        inv_lut[ 75] = 16'd874;
        inv_lut[ 76] = 16'd862;
        inv_lut[ 77] = 16'd851;
        inv_lut[ 78] = 16'd840;
        inv_lut[ 79] = 16'd830;
        inv_lut[ 80] = 16'd819;
        inv_lut[ 81] = 16'd809;
        inv_lut[ 82] = 16'd799;
        inv_lut[ 83] = 16'd790;
        inv_lut[ 84] = 16'd780;
        inv_lut[ 85] = 16'd771;
        inv_lut[ 86] = 16'd762;
        inv_lut[ 87] = 16'd753;
        inv_lut[ 88] = 16'd745;
        inv_lut[ 89] = 16'd736;
        inv_lut[ 90] = 16'd728;
        inv_lut[ 91] = 16'd720;
        inv_lut[ 92] = 16'd712;
        inv_lut[ 93] = 16'd705;
        inv_lut[ 94] = 16'd697;
        inv_lut[ 95] = 16'd690;
        inv_lut[ 96] = 16'd683;
        inv_lut[ 97] = 16'd676;
        inv_lut[ 98] = 16'd669;
        inv_lut[ 99] = 16'd662;
        inv_lut[100] = 16'd655;
        inv_lut[101] = 16'd649;
        inv_lut[102] = 16'd643;
        inv_lut[103] = 16'd636;
        inv_lut[104] = 16'd630;
        inv_lut[105] = 16'd624;
        inv_lut[106] = 16'd618;
        inv_lut[107] = 16'd612;
        inv_lut[108] = 16'd607;
        inv_lut[109] = 16'd601;
        inv_lut[110] = 16'd596;
        inv_lut[111] = 16'd590;
        inv_lut[112] = 16'd585;
        inv_lut[113] = 16'd580;
        inv_lut[114] = 16'd575;
        inv_lut[115] = 16'd570;
        inv_lut[116] = 16'd565;
        inv_lut[117] = 16'd560;
        inv_lut[118] = 16'd555;
        inv_lut[119] = 16'd551;
        inv_lut[120] = 16'd546;
        inv_lut[121] = 16'd542;
        inv_lut[122] = 16'd537;
        inv_lut[123] = 16'd533;
        inv_lut[124] = 16'd529;
        inv_lut[125] = 16'd524;
        inv_lut[126] = 16'd520;
        inv_lut[127] = 16'd516;
        inv_lut[128] = 16'd512;
        inv_lut[129] = 16'd508;
        inv_lut[130] = 16'd504;
        inv_lut[131] = 16'd500;
        inv_lut[132] = 16'd496;
        inv_lut[133] = 16'd493;
        inv_lut[134] = 16'd489;
        inv_lut[135] = 16'd485;
        inv_lut[136] = 16'd482;
        inv_lut[137] = 16'd478;
        inv_lut[138] = 16'd475;
        inv_lut[139] = 16'd471;
        inv_lut[140] = 16'd468;
        inv_lut[141] = 16'd465;
        inv_lut[142] = 16'd462;
        inv_lut[143] = 16'd458;
        inv_lut[144] = 16'd455;
        inv_lut[145] = 16'd452;
        inv_lut[146] = 16'd449;
        inv_lut[147] = 16'd446;
        inv_lut[148] = 16'd443;
        inv_lut[149] = 16'd440;
        inv_lut[150] = 16'd437;
        inv_lut[151] = 16'd434;
        inv_lut[152] = 16'd431;
        inv_lut[153] = 16'd428;
        inv_lut[154] = 16'd426;
        inv_lut[155] = 16'd423;
        inv_lut[156] = 16'd420;
        inv_lut[157] = 16'd417;
        inv_lut[158] = 16'd415;
        inv_lut[159] = 16'd412;
        inv_lut[160] = 16'd410;
        inv_lut[161] = 16'd407;
        inv_lut[162] = 16'd405;
        inv_lut[163] = 16'd402;
        inv_lut[164] = 16'd400;
        inv_lut[165] = 16'd397;
        inv_lut[166] = 16'd395;
        inv_lut[167] = 16'd392;
        inv_lut[168] = 16'd390;
        inv_lut[169] = 16'd388;
        inv_lut[170] = 16'd386;
        inv_lut[171] = 16'd383;
        inv_lut[172] = 16'd381;
        inv_lut[173] = 16'd379;
        inv_lut[174] = 16'd377;
        inv_lut[175] = 16'd374;
        inv_lut[176] = 16'd372;
        inv_lut[177] = 16'd370;
        inv_lut[178] = 16'd368;
        inv_lut[179] = 16'd366;
        inv_lut[180] = 16'd364;
        inv_lut[181] = 16'd362;
        inv_lut[182] = 16'd360;
        inv_lut[183] = 16'd358;
        inv_lut[184] = 16'd356;
        inv_lut[185] = 16'd354;
        inv_lut[186] = 16'd352;
        inv_lut[187] = 16'd350;
        inv_lut[188] = 16'd349;
        inv_lut[189] = 16'd347;
        inv_lut[190] = 16'd345;
        inv_lut[191] = 16'd343;
        inv_lut[192] = 16'd341;
        inv_lut[193] = 16'd340;
        inv_lut[194] = 16'd338;
        inv_lut[195] = 16'd336;
        inv_lut[196] = 16'd334;
        inv_lut[197] = 16'd333;
        inv_lut[198] = 16'd331;
        inv_lut[199] = 16'd329;
        inv_lut[200] = 16'd328;
        inv_lut[201] = 16'd326;
        inv_lut[202] = 16'd324;
        inv_lut[203] = 16'd323;
        inv_lut[204] = 16'd321;
        inv_lut[205] = 16'd320;
        inv_lut[206] = 16'd318;
        inv_lut[207] = 16'd317;
        inv_lut[208] = 16'd315;
        inv_lut[209] = 16'd314;
        inv_lut[210] = 16'd312;
        inv_lut[211] = 16'd311;
        inv_lut[212] = 16'd309;
        inv_lut[213] = 16'd308;
        inv_lut[214] = 16'd306;
        inv_lut[215] = 16'd305;
        inv_lut[216] = 16'd303;
        inv_lut[217] = 16'd302;
        inv_lut[218] = 16'd301;
        inv_lut[219] = 16'd299;
        inv_lut[220] = 16'd298;
        inv_lut[221] = 16'd297;
        inv_lut[222] = 16'd295;
        inv_lut[223] = 16'd294;
        inv_lut[224] = 16'd293;
        inv_lut[225] = 16'd291;
        inv_lut[226] = 16'd290;
        inv_lut[227] = 16'd289;
        inv_lut[228] = 16'd287;
        inv_lut[229] = 16'd286;
        inv_lut[230] = 16'd285;
        inv_lut[231] = 16'd284;
        inv_lut[232] = 16'd282;
        inv_lut[233] = 16'd281;
        inv_lut[234] = 16'd280;
        inv_lut[235] = 16'd279;
        inv_lut[236] = 16'd278;
        inv_lut[237] = 16'd277;
        inv_lut[238] = 16'd275;
        inv_lut[239] = 16'd274;
        inv_lut[240] = 16'd273;
        inv_lut[241] = 16'd272;
        inv_lut[242] = 16'd271;
        inv_lut[243] = 16'd270;
        inv_lut[244] = 16'd269;
        inv_lut[245] = 16'd267;
        inv_lut[246] = 16'd266;
        inv_lut[247] = 16'd265;
        inv_lut[248] = 16'd264;
        inv_lut[249] = 16'd263;
        inv_lut[250] = 16'd262;
        inv_lut[251] = 16'd261;
        inv_lut[252] = 16'd260;
        inv_lut[253] = 16'd259;
        inv_lut[254] = 16'd258;
        inv_lut[255] = 16'd257;
        inv_lut[256] = 16'd256;
        inv_lut[257] = 16'd255;
        inv_lut[258] = 16'd254;
        inv_lut[259] = 16'd253;
        inv_lut[260] = 16'd252;
        inv_lut[261] = 16'd251;
        inv_lut[262] = 16'd250;
        inv_lut[263] = 16'd249;
        inv_lut[264] = 16'd248;
        inv_lut[265] = 16'd247;
        inv_lut[266] = 16'd246;
        inv_lut[267] = 16'd245;
        inv_lut[268] = 16'd245;
        inv_lut[269] = 16'd244;
        inv_lut[270] = 16'd243;
        inv_lut[271] = 16'd242;
        inv_lut[272] = 16'd241;
        inv_lut[273] = 16'd240;
        inv_lut[274] = 16'd239;
        inv_lut[275] = 16'd238;
        inv_lut[276] = 16'd237;
        inv_lut[277] = 16'd237;
        inv_lut[278] = 16'd236;
        inv_lut[279] = 16'd235;
        inv_lut[280] = 16'd234;
        inv_lut[281] = 16'd233;
        inv_lut[282] = 16'd232;
        inv_lut[283] = 16'd232;
        inv_lut[284] = 16'd231;
        inv_lut[285] = 16'd230;
        inv_lut[286] = 16'd229;
        inv_lut[287] = 16'd228;
        inv_lut[288] = 16'd228;
        inv_lut[289] = 16'd227;
        inv_lut[290] = 16'd226;
        inv_lut[291] = 16'd225;
        inv_lut[292] = 16'd224;
        inv_lut[293] = 16'd224;
        inv_lut[294] = 16'd223;
        inv_lut[295] = 16'd222;
        inv_lut[296] = 16'd221;
        inv_lut[297] = 16'd221;
        inv_lut[298] = 16'd220;
        inv_lut[299] = 16'd219;
        inv_lut[300] = 16'd218;
        inv_lut[301] = 16'd218;
        inv_lut[302] = 16'd217;
        inv_lut[303] = 16'd216;
        inv_lut[304] = 16'd216;
        inv_lut[305] = 16'd215;
        inv_lut[306] = 16'd214;
        inv_lut[307] = 16'd213;
        inv_lut[308] = 16'd213;
        inv_lut[309] = 16'd212;
        inv_lut[310] = 16'd211;
        inv_lut[311] = 16'd211;
        inv_lut[312] = 16'd210;
        inv_lut[313] = 16'd209;
        inv_lut[314] = 16'd209;
        inv_lut[315] = 16'd208;
        inv_lut[316] = 16'd207;
        inv_lut[317] = 16'd207;
        inv_lut[318] = 16'd206;
        inv_lut[319] = 16'd205;
        inv_lut[320] = 16'd205;
        inv_lut[321] = 16'd204;
        inv_lut[322] = 16'd204;
        inv_lut[323] = 16'd203;
        inv_lut[324] = 16'd202;
        inv_lut[325] = 16'd202;
        inv_lut[326] = 16'd201;
        inv_lut[327] = 16'd200;
        inv_lut[328] = 16'd200;
        inv_lut[329] = 16'd199;
        inv_lut[330] = 16'd199;
        inv_lut[331] = 16'd198;
        inv_lut[332] = 16'd197;
        inv_lut[333] = 16'd197;
        inv_lut[334] = 16'd196;
        inv_lut[335] = 16'd196;
        inv_lut[336] = 16'd195;
        inv_lut[337] = 16'd194;
        inv_lut[338] = 16'd194;
        inv_lut[339] = 16'd193;
        inv_lut[340] = 16'd193;
        inv_lut[341] = 16'd192;
        inv_lut[342] = 16'd192;
        inv_lut[343] = 16'd191;
        inv_lut[344] = 16'd191;
        inv_lut[345] = 16'd190;
        inv_lut[346] = 16'd189;
        inv_lut[347] = 16'd189;
        inv_lut[348] = 16'd188;
        inv_lut[349] = 16'd188;
        inv_lut[350] = 16'd187;
        inv_lut[351] = 16'd187;
        inv_lut[352] = 16'd186;
        inv_lut[353] = 16'd186;
        inv_lut[354] = 16'd185;
        inv_lut[355] = 16'd185;
        inv_lut[356] = 16'd184;
        inv_lut[357] = 16'd184;
        inv_lut[358] = 16'd183;
        inv_lut[359] = 16'd183;
        inv_lut[360] = 16'd182;
        inv_lut[361] = 16'd182;
        inv_lut[362] = 16'd181;
        inv_lut[363] = 16'd181;
        inv_lut[364] = 16'd180;
        inv_lut[365] = 16'd180;
        inv_lut[366] = 16'd179;
        inv_lut[367] = 16'd179;
        inv_lut[368] = 16'd178;
        inv_lut[369] = 16'd178;
        inv_lut[370] = 16'd177;
        inv_lut[371] = 16'd177;
        inv_lut[372] = 16'd176;
        inv_lut[373] = 16'd176;
        inv_lut[374] = 16'd175;
        inv_lut[375] = 16'd175;
        inv_lut[376] = 16'd174;
        inv_lut[377] = 16'd174;
        inv_lut[378] = 16'd173;
        inv_lut[379] = 16'd173;
        inv_lut[380] = 16'd172;
        inv_lut[381] = 16'd172;
        inv_lut[382] = 16'd172;
        inv_lut[383] = 16'd171;
        inv_lut[384] = 16'd171;
        inv_lut[385] = 16'd170;
        inv_lut[386] = 16'd170;
        inv_lut[387] = 16'd169;
        inv_lut[388] = 16'd169;
        inv_lut[389] = 16'd168;
        inv_lut[390] = 16'd168;
        inv_lut[391] = 16'd168;
        inv_lut[392] = 16'd167;
        inv_lut[393] = 16'd167;
        inv_lut[394] = 16'd166;
        inv_lut[395] = 16'd166;
        inv_lut[396] = 16'd165;
        inv_lut[397] = 16'd165;
        inv_lut[398] = 16'd165;
        inv_lut[399] = 16'd164;
        inv_lut[400] = 16'd164;
        inv_lut[401] = 16'd163;
        inv_lut[402] = 16'd163;
        inv_lut[403] = 16'd163;
        inv_lut[404] = 16'd162;
        inv_lut[405] = 16'd162;
        inv_lut[406] = 16'd161;
        inv_lut[407] = 16'd161;
        inv_lut[408] = 16'd161;
        inv_lut[409] = 16'd160;
        inv_lut[410] = 16'd160;
        inv_lut[411] = 16'd159;
        inv_lut[412] = 16'd159;
        inv_lut[413] = 16'd159;
        inv_lut[414] = 16'd158;
        inv_lut[415] = 16'd158;
        inv_lut[416] = 16'd158;
        inv_lut[417] = 16'd157;
        inv_lut[418] = 16'd157;
        inv_lut[419] = 16'd156;
        inv_lut[420] = 16'd156;
        inv_lut[421] = 16'd156;
        inv_lut[422] = 16'd155;
        inv_lut[423] = 16'd155;
        inv_lut[424] = 16'd155;
        inv_lut[425] = 16'd154;
        inv_lut[426] = 16'd154;
        inv_lut[427] = 16'd153;
        inv_lut[428] = 16'd153;
        inv_lut[429] = 16'd153;
        inv_lut[430] = 16'd152;
        inv_lut[431] = 16'd152;
        inv_lut[432] = 16'd152;
        inv_lut[433] = 16'd151;
        inv_lut[434] = 16'd151;
        inv_lut[435] = 16'd151;
        inv_lut[436] = 16'd150;
        inv_lut[437] = 16'd150;
        inv_lut[438] = 16'd150;
        inv_lut[439] = 16'd149;
        inv_lut[440] = 16'd149;
        inv_lut[441] = 16'd149;
        inv_lut[442] = 16'd148;
        inv_lut[443] = 16'd148;
        inv_lut[444] = 16'd148;
        inv_lut[445] = 16'd147;
        inv_lut[446] = 16'd147;
        inv_lut[447] = 16'd147;
        inv_lut[448] = 16'd146;
        inv_lut[449] = 16'd146;
        inv_lut[450] = 16'd146;
        inv_lut[451] = 16'd145;
        inv_lut[452] = 16'd145;
        inv_lut[453] = 16'd145;
        inv_lut[454] = 16'd144;
        inv_lut[455] = 16'd144;
        inv_lut[456] = 16'd144;
        inv_lut[457] = 16'd143;
        inv_lut[458] = 16'd143;
        inv_lut[459] = 16'd143;
        inv_lut[460] = 16'd142;
        inv_lut[461] = 16'd142;
        inv_lut[462] = 16'd142;
        inv_lut[463] = 16'd142;
        inv_lut[464] = 16'd141;
        inv_lut[465] = 16'd141;
        inv_lut[466] = 16'd141;
        inv_lut[467] = 16'd140;
        inv_lut[468] = 16'd140;
        inv_lut[469] = 16'd140;
        inv_lut[470] = 16'd139;
        inv_lut[471] = 16'd139;
        inv_lut[472] = 16'd139;
        inv_lut[473] = 16'd139;
        inv_lut[474] = 16'd138;
        inv_lut[475] = 16'd138;
        inv_lut[476] = 16'd138;
        inv_lut[477] = 16'd137;
        inv_lut[478] = 16'd137;
        inv_lut[479] = 16'd137;
        inv_lut[480] = 16'd137;
        inv_lut[481] = 16'd136;
        inv_lut[482] = 16'd136;
        inv_lut[483] = 16'd136;
        inv_lut[484] = 16'd135;
        inv_lut[485] = 16'd135;
        inv_lut[486] = 16'd135;
        inv_lut[487] = 16'd135;
        inv_lut[488] = 16'd134;
        inv_lut[489] = 16'd134;
        inv_lut[490] = 16'd134;
        inv_lut[491] = 16'd133;
        inv_lut[492] = 16'd133;
        inv_lut[493] = 16'd133;
        inv_lut[494] = 16'd133;
        inv_lut[495] = 16'd132;
        inv_lut[496] = 16'd132;
        inv_lut[497] = 16'd132;
        inv_lut[498] = 16'd132;
        inv_lut[499] = 16'd131;
        inv_lut[500] = 16'd131;
        inv_lut[501] = 16'd131;
        inv_lut[502] = 16'd131;
        inv_lut[503] = 16'd130;
        inv_lut[504] = 16'd130;
        inv_lut[505] = 16'd130;
        inv_lut[506] = 16'd130;
        inv_lut[507] = 16'd129;
        inv_lut[508] = 16'd129;
        inv_lut[509] = 16'd129;
        inv_lut[510] = 16'd129;
        inv_lut[511] = 16'd128;
        inv_lut_func = inv_lut[in];
    end
endfunction
endmodule
