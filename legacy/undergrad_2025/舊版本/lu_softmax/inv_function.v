module inv_func_tb (

       );

function [15:0] inv_lut;  // Q0.16 output
    input [8:0] in;
    reg [15:0] inv_lut_LUT [0:511];
    begin
        inv_lut_LUT[  0] = 16'd0;
        inv_lut_LUT[  1] = 16'd65535;
        inv_lut_LUT[  2] = 16'd32768;
        inv_lut_LUT[  3] = 16'd21845;
        inv_lut_LUT[  4] = 16'd16384;
        inv_lut_LUT[  5] = 16'd13107;
        inv_lut_LUT[  6] = 16'd10923;
        inv_lut_LUT[  7] = 16'd9362;
        inv_lut_LUT[  8] = 16'd8192;
        inv_lut_LUT[  9] = 16'd7282;
        inv_lut_LUT[ 10] = 16'd6554;
        inv_lut_LUT[ 11] = 16'd5958;
        inv_lut_LUT[ 12] = 16'd5461;
        inv_lut_LUT[ 13] = 16'd5041;
        inv_lut_LUT[ 14] = 16'd4681;
        inv_lut_LUT[ 15] = 16'd4369;
        inv_lut_LUT[ 16] = 16'd4096;
        inv_lut_LUT[ 17] = 16'd3855;
        inv_lut_LUT[ 18] = 16'd3641;
        inv_lut_LUT[ 19] = 16'd3449;
        inv_lut_LUT[ 20] = 16'd3277;
        inv_lut_LUT[ 21] = 16'd3121;
        inv_lut_LUT[ 22] = 16'd2979;
        inv_lut_LUT[ 23] = 16'd2849;
        inv_lut_LUT[ 24] = 16'd2731;
        inv_lut_LUT[ 25] = 16'd2621;
        inv_lut_LUT[ 26] = 16'd2521;
        inv_lut_LUT[ 27] = 16'd2427;
        inv_lut_LUT[ 28] = 16'd2341;
        inv_lut_LUT[ 29] = 16'd2260;
        inv_lut_LUT[ 30] = 16'd2185;
        inv_lut_LUT[ 31] = 16'd2114;
        inv_lut_LUT[ 32] = 16'd2048;
        inv_lut_LUT[ 33] = 16'd1986;
        inv_lut_LUT[ 34] = 16'd1928;
        inv_lut_LUT[ 35] = 16'd1872;
        inv_lut_LUT[ 36] = 16'd1820;
        inv_lut_LUT[ 37] = 16'd1771;
        inv_lut_LUT[ 38] = 16'd1725;
        inv_lut_LUT[ 39] = 16'd1680;
        inv_lut_LUT[ 40] = 16'd1638;
        inv_lut_LUT[ 41] = 16'd1598;
        inv_lut_LUT[ 42] = 16'd1560;
        inv_lut_LUT[ 43] = 16'd1524;
        inv_lut_LUT[ 44] = 16'd1489;
        inv_lut_LUT[ 45] = 16'd1456;
        inv_lut_LUT[ 46] = 16'd1425;
        inv_lut_LUT[ 47] = 16'd1394;
        inv_lut_LUT[ 48] = 16'd1365;
        inv_lut_LUT[ 49] = 16'd1337;
        inv_lut_LUT[ 50] = 16'd1311;
        inv_lut_LUT[ 51] = 16'd1285;
        inv_lut_LUT[ 52] = 16'd1260;
        inv_lut_LUT[ 53] = 16'd1237;
        inv_lut_LUT[ 54] = 16'd1214;
        inv_lut_LUT[ 55] = 16'd1192;
        inv_lut_LUT[ 56] = 16'd1170;
        inv_lut_LUT[ 57] = 16'd1150;
        inv_lut_LUT[ 58] = 16'd1130;
        inv_lut_LUT[ 59] = 16'd1111;
        inv_lut_LUT[ 60] = 16'd1092;
        inv_lut_LUT[ 61] = 16'd1074;
        inv_lut_LUT[ 62] = 16'd1057;
        inv_lut_LUT[ 63] = 16'd1040;
        inv_lut_LUT[ 64] = 16'd1024;
        inv_lut_LUT[ 65] = 16'd1008;
        inv_lut_LUT[ 66] = 16'd993;
        inv_lut_LUT[ 67] = 16'd978;
        inv_lut_LUT[ 68] = 16'd964;
        inv_lut_LUT[ 69] = 16'd950;
        inv_lut_LUT[ 70] = 16'd936;
        inv_lut_LUT[ 71] = 16'd923;
        inv_lut_LUT[ 72] = 16'd910;
        inv_lut_LUT[ 73] = 16'd898;
        inv_lut_LUT[ 74] = 16'd886;
        inv_lut_LUT[ 75] = 16'd874;
        inv_lut_LUT[ 76] = 16'd862;
        inv_lut_LUT[ 77] = 16'd851;
        inv_lut_LUT[ 78] = 16'd840;
        inv_lut_LUT[ 79] = 16'd830;
        inv_lut_LUT[ 80] = 16'd819;
        inv_lut_LUT[ 81] = 16'd809;
        inv_lut_LUT[ 82] = 16'd799;
        inv_lut_LUT[ 83] = 16'd790;
        inv_lut_LUT[ 84] = 16'd780;
        inv_lut_LUT[ 85] = 16'd771;
        inv_lut_LUT[ 86] = 16'd762;
        inv_lut_LUT[ 87] = 16'd753;
        inv_lut_LUT[ 88] = 16'd745;
        inv_lut_LUT[ 89] = 16'd736;
        inv_lut_LUT[ 90] = 16'd728;
        inv_lut_LUT[ 91] = 16'd720;
        inv_lut_LUT[ 92] = 16'd712;
        inv_lut_LUT[ 93] = 16'd705;
        inv_lut_LUT[ 94] = 16'd697;
        inv_lut_LUT[ 95] = 16'd690;
        inv_lut_LUT[ 96] = 16'd683;
        inv_lut_LUT[ 97] = 16'd676;
        inv_lut_LUT[ 98] = 16'd669;
        inv_lut_LUT[ 99] = 16'd662;
        inv_lut_LUT[100] = 16'd655;
        inv_lut_LUT[101] = 16'd649;
        inv_lut_LUT[102] = 16'd643;
        inv_lut_LUT[103] = 16'd636;
        inv_lut_LUT[104] = 16'd630;
        inv_lut_LUT[105] = 16'd624;
        inv_lut_LUT[106] = 16'd618;
        inv_lut_LUT[107] = 16'd612;
        inv_lut_LUT[108] = 16'd607;
        inv_lut_LUT[109] = 16'd601;
        inv_lut_LUT[110] = 16'd596;
        inv_lut_LUT[111] = 16'd590;
        inv_lut_LUT[112] = 16'd585;
        inv_lut_LUT[113] = 16'd580;
        inv_lut_LUT[114] = 16'd575;
        inv_lut_LUT[115] = 16'd570;
        inv_lut_LUT[116] = 16'd565;
        inv_lut_LUT[117] = 16'd560;
        inv_lut_LUT[118] = 16'd555;
        inv_lut_LUT[119] = 16'd551;
        inv_lut_LUT[120] = 16'd546;
        inv_lut_LUT[121] = 16'd542;
        inv_lut_LUT[122] = 16'd537;
        inv_lut_LUT[123] = 16'd533;
        inv_lut_LUT[124] = 16'd529;
        inv_lut_LUT[125] = 16'd524;
        inv_lut_LUT[126] = 16'd520;
        inv_lut_LUT[127] = 16'd516;
        inv_lut_LUT[128] = 16'd512;
        inv_lut_LUT[129] = 16'd508;
        inv_lut_LUT[130] = 16'd504;
        inv_lut_LUT[131] = 16'd500;
        inv_lut_LUT[132] = 16'd496;
        inv_lut_LUT[133] = 16'd493;
        inv_lut_LUT[134] = 16'd489;
        inv_lut_LUT[135] = 16'd485;
        inv_lut_LUT[136] = 16'd482;
        inv_lut_LUT[137] = 16'd478;
        inv_lut_LUT[138] = 16'd475;
        inv_lut_LUT[139] = 16'd471;
        inv_lut_LUT[140] = 16'd468;
        inv_lut_LUT[141] = 16'd465;
        inv_lut_LUT[142] = 16'd462;
        inv_lut_LUT[143] = 16'd458;
        inv_lut_LUT[144] = 16'd455;
        inv_lut_LUT[145] = 16'd452;
        inv_lut_LUT[146] = 16'd449;
        inv_lut_LUT[147] = 16'd446;
        inv_lut_LUT[148] = 16'd443;
        inv_lut_LUT[149] = 16'd440;
        inv_lut_LUT[150] = 16'd437;
        inv_lut_LUT[151] = 16'd434;
        inv_lut_LUT[152] = 16'd431;
        inv_lut_LUT[153] = 16'd428;
        inv_lut_LUT[154] = 16'd426;
        inv_lut_LUT[155] = 16'd423;
        inv_lut_LUT[156] = 16'd420;
        inv_lut_LUT[157] = 16'd417;
        inv_lut_LUT[158] = 16'd415;
        inv_lut_LUT[159] = 16'd412;
        inv_lut_LUT[160] = 16'd410;
        inv_lut_LUT[161] = 16'd407;
        inv_lut_LUT[162] = 16'd405;
        inv_lut_LUT[163] = 16'd402;
        inv_lut_LUT[164] = 16'd400;
        inv_lut_LUT[165] = 16'd397;
        inv_lut_LUT[166] = 16'd395;
        inv_lut_LUT[167] = 16'd392;
        inv_lut_LUT[168] = 16'd390;
        inv_lut_LUT[169] = 16'd388;
        inv_lut_LUT[170] = 16'd386;
        inv_lut_LUT[171] = 16'd383;
        inv_lut_LUT[172] = 16'd381;
        inv_lut_LUT[173] = 16'd379;
        inv_lut_LUT[174] = 16'd377;
        inv_lut_LUT[175] = 16'd374;
        inv_lut_LUT[176] = 16'd372;
        inv_lut_LUT[177] = 16'd370;
        inv_lut_LUT[178] = 16'd368;
        inv_lut_LUT[179] = 16'd366;
        inv_lut_LUT[180] = 16'd364;
        inv_lut_LUT[181] = 16'd362;
        inv_lut_LUT[182] = 16'd360;
        inv_lut_LUT[183] = 16'd358;
        inv_lut_LUT[184] = 16'd356;
        inv_lut_LUT[185] = 16'd354;
        inv_lut_LUT[186] = 16'd352;
        inv_lut_LUT[187] = 16'd350;
        inv_lut_LUT[188] = 16'd349;
        inv_lut_LUT[189] = 16'd347;
        inv_lut_LUT[190] = 16'd345;
        inv_lut_LUT[191] = 16'd343;
        inv_lut_LUT[192] = 16'd341;
        inv_lut_LUT[193] = 16'd340;
        inv_lut_LUT[194] = 16'd338;
        inv_lut_LUT[195] = 16'd336;
        inv_lut_LUT[196] = 16'd334;
        inv_lut_LUT[197] = 16'd333;
        inv_lut_LUT[198] = 16'd331;
        inv_lut_LUT[199] = 16'd329;
        inv_lut_LUT[200] = 16'd328;
        inv_lut_LUT[201] = 16'd326;
        inv_lut_LUT[202] = 16'd324;
        inv_lut_LUT[203] = 16'd323;
        inv_lut_LUT[204] = 16'd321;
        inv_lut_LUT[205] = 16'd320;
        inv_lut_LUT[206] = 16'd318;
        inv_lut_LUT[207] = 16'd317;
        inv_lut_LUT[208] = 16'd315;
        inv_lut_LUT[209] = 16'd314;
        inv_lut_LUT[210] = 16'd312;
        inv_lut_LUT[211] = 16'd311;
        inv_lut_LUT[212] = 16'd309;
        inv_lut_LUT[213] = 16'd308;
        inv_lut_LUT[214] = 16'd306;
        inv_lut_LUT[215] = 16'd305;
        inv_lut_LUT[216] = 16'd303;
        inv_lut_LUT[217] = 16'd302;
        inv_lut_LUT[218] = 16'd301;
        inv_lut_LUT[219] = 16'd299;
        inv_lut_LUT[220] = 16'd298;
        inv_lut_LUT[221] = 16'd297;
        inv_lut_LUT[222] = 16'd295;
        inv_lut_LUT[223] = 16'd294;
        inv_lut_LUT[224] = 16'd293;
        inv_lut_LUT[225] = 16'd291;
        inv_lut_LUT[226] = 16'd290;
        inv_lut_LUT[227] = 16'd289;
        inv_lut_LUT[228] = 16'd287;
        inv_lut_LUT[229] = 16'd286;
        inv_lut_LUT[230] = 16'd285;
        inv_lut_LUT[231] = 16'd284;
        inv_lut_LUT[232] = 16'd282;
        inv_lut_LUT[233] = 16'd281;
        inv_lut_LUT[234] = 16'd280;
        inv_lut_LUT[235] = 16'd279;
        inv_lut_LUT[236] = 16'd278;
        inv_lut_LUT[237] = 16'd277;
        inv_lut_LUT[238] = 16'd275;
        inv_lut_LUT[239] = 16'd274;
        inv_lut_LUT[240] = 16'd273;
        inv_lut_LUT[241] = 16'd272;
        inv_lut_LUT[242] = 16'd271;
        inv_lut_LUT[243] = 16'd270;
        inv_lut_LUT[244] = 16'd269;
        inv_lut_LUT[245] = 16'd267;
        inv_lut_LUT[246] = 16'd266;
        inv_lut_LUT[247] = 16'd265;
        inv_lut_LUT[248] = 16'd264;
        inv_lut_LUT[249] = 16'd263;
        inv_lut_LUT[250] = 16'd262;
        inv_lut_LUT[251] = 16'd261;
        inv_lut_LUT[252] = 16'd260;
        inv_lut_LUT[253] = 16'd259;
        inv_lut_LUT[254] = 16'd258;
        inv_lut_LUT[255] = 16'd257;
        inv_lut_LUT[256] = 16'd256;
        inv_lut_LUT[257] = 16'd255;
        inv_lut_LUT[258] = 16'd254;
        inv_lut_LUT[259] = 16'd253;
        inv_lut_LUT[260] = 16'd252;
        inv_lut_LUT[261] = 16'd251;
        inv_lut_LUT[262] = 16'd250;
        inv_lut_LUT[263] = 16'd249;
        inv_lut_LUT[264] = 16'd248;
        inv_lut_LUT[265] = 16'd247;
        inv_lut_LUT[266] = 16'd246;
        inv_lut_LUT[267] = 16'd245;
        inv_lut_LUT[268] = 16'd245;
        inv_lut_LUT[269] = 16'd244;
        inv_lut_LUT[270] = 16'd243;
        inv_lut_LUT[271] = 16'd242;
        inv_lut_LUT[272] = 16'd241;
        inv_lut_LUT[273] = 16'd240;
        inv_lut_LUT[274] = 16'd239;
        inv_lut_LUT[275] = 16'd238;
        inv_lut_LUT[276] = 16'd237;
        inv_lut_LUT[277] = 16'd237;
        inv_lut_LUT[278] = 16'd236;
        inv_lut_LUT[279] = 16'd235;
        inv_lut_LUT[280] = 16'd234;
        inv_lut_LUT[281] = 16'd233;
        inv_lut_LUT[282] = 16'd232;
        inv_lut_LUT[283] = 16'd232;
        inv_lut_LUT[284] = 16'd231;
        inv_lut_LUT[285] = 16'd230;
        inv_lut_LUT[286] = 16'd229;
        inv_lut_LUT[287] = 16'd228;
        inv_lut_LUT[288] = 16'd228;
        inv_lut_LUT[289] = 16'd227;
        inv_lut_LUT[290] = 16'd226;
        inv_lut_LUT[291] = 16'd225;
        inv_lut_LUT[292] = 16'd224;
        inv_lut_LUT[293] = 16'd224;
        inv_lut_LUT[294] = 16'd223;
        inv_lut_LUT[295] = 16'd222;
        inv_lut_LUT[296] = 16'd221;
        inv_lut_LUT[297] = 16'd221;
        inv_lut_LUT[298] = 16'd220;
        inv_lut_LUT[299] = 16'd219;
        inv_lut_LUT[300] = 16'd218;
        inv_lut_LUT[301] = 16'd218;
        inv_lut_LUT[302] = 16'd217;
        inv_lut_LUT[303] = 16'd216;
        inv_lut_LUT[304] = 16'd216;
        inv_lut_LUT[305] = 16'd215;
        inv_lut_LUT[306] = 16'd214;
        inv_lut_LUT[307] = 16'd213;
        inv_lut_LUT[308] = 16'd213;
        inv_lut_LUT[309] = 16'd212;
        inv_lut_LUT[310] = 16'd211;
        inv_lut_LUT[311] = 16'd211;
        inv_lut_LUT[312] = 16'd210;
        inv_lut_LUT[313] = 16'd209;
        inv_lut_LUT[314] = 16'd209;
        inv_lut_LUT[315] = 16'd208;
        inv_lut_LUT[316] = 16'd207;
        inv_lut_LUT[317] = 16'd207;
        inv_lut_LUT[318] = 16'd206;
        inv_lut_LUT[319] = 16'd205;
        inv_lut_LUT[320] = 16'd205;
        inv_lut_LUT[321] = 16'd204;
        inv_lut_LUT[322] = 16'd204;
        inv_lut_LUT[323] = 16'd203;
        inv_lut_LUT[324] = 16'd202;
        inv_lut_LUT[325] = 16'd202;
        inv_lut_LUT[326] = 16'd201;
        inv_lut_LUT[327] = 16'd200;
        inv_lut_LUT[328] = 16'd200;
        inv_lut_LUT[329] = 16'd199;
        inv_lut_LUT[330] = 16'd199;
        inv_lut_LUT[331] = 16'd198;
        inv_lut_LUT[332] = 16'd197;
        inv_lut_LUT[333] = 16'd197;
        inv_lut_LUT[334] = 16'd196;
        inv_lut_LUT[335] = 16'd196;
        inv_lut_LUT[336] = 16'd195;
        inv_lut_LUT[337] = 16'd194;
        inv_lut_LUT[338] = 16'd194;
        inv_lut_LUT[339] = 16'd193;
        inv_lut_LUT[340] = 16'd193;
        inv_lut_LUT[341] = 16'd192;
        inv_lut_LUT[342] = 16'd192;
        inv_lut_LUT[343] = 16'd191;
        inv_lut_LUT[344] = 16'd191;
        inv_lut_LUT[345] = 16'd190;
        inv_lut_LUT[346] = 16'd189;
        inv_lut_LUT[347] = 16'd189;
        inv_lut_LUT[348] = 16'd188;
        inv_lut_LUT[349] = 16'd188;
        inv_lut_LUT[350] = 16'd187;
        inv_lut_LUT[351] = 16'd187;
        inv_lut_LUT[352] = 16'd186;
        inv_lut_LUT[353] = 16'd186;
        inv_lut_LUT[354] = 16'd185;
        inv_lut_LUT[355] = 16'd185;
        inv_lut_LUT[356] = 16'd184;
        inv_lut_LUT[357] = 16'd184;
        inv_lut_LUT[358] = 16'd183;
        inv_lut_LUT[359] = 16'd183;
        inv_lut_LUT[360] = 16'd182;
        inv_lut_LUT[361] = 16'd182;
        inv_lut_LUT[362] = 16'd181;
        inv_lut_LUT[363] = 16'd181;
        inv_lut_LUT[364] = 16'd180;
        inv_lut_LUT[365] = 16'd180;
        inv_lut_LUT[366] = 16'd179;
        inv_lut_LUT[367] = 16'd179;
        inv_lut_LUT[368] = 16'd178;
        inv_lut_LUT[369] = 16'd178;
        inv_lut_LUT[370] = 16'd177;
        inv_lut_LUT[371] = 16'd177;
        inv_lut_LUT[372] = 16'd176;
        inv_lut_LUT[373] = 16'd176;
        inv_lut_LUT[374] = 16'd175;
        inv_lut_LUT[375] = 16'd175;
        inv_lut_LUT[376] = 16'd174;
        inv_lut_LUT[377] = 16'd174;
        inv_lut_LUT[378] = 16'd173;
        inv_lut_LUT[379] = 16'd173;
        inv_lut_LUT[380] = 16'd172;
        inv_lut_LUT[381] = 16'd172;
        inv_lut_LUT[382] = 16'd172;
        inv_lut_LUT[383] = 16'd171;
        inv_lut_LUT[384] = 16'd171;
        inv_lut_LUT[385] = 16'd170;
        inv_lut_LUT[386] = 16'd170;
        inv_lut_LUT[387] = 16'd169;
        inv_lut_LUT[388] = 16'd169;
        inv_lut_LUT[389] = 16'd168;
        inv_lut_LUT[390] = 16'd168;
        inv_lut_LUT[391] = 16'd168;
        inv_lut_LUT[392] = 16'd167;
        inv_lut_LUT[393] = 16'd167;
        inv_lut_LUT[394] = 16'd166;
        inv_lut_LUT[395] = 16'd166;
        inv_lut_LUT[396] = 16'd165;
        inv_lut_LUT[397] = 16'd165;
        inv_lut_LUT[398] = 16'd165;
        inv_lut_LUT[399] = 16'd164;
        inv_lut_LUT[400] = 16'd164;
        inv_lut_LUT[401] = 16'd163;
        inv_lut_LUT[402] = 16'd163;
        inv_lut_LUT[403] = 16'd163;
        inv_lut_LUT[404] = 16'd162;
        inv_lut_LUT[405] = 16'd162;
        inv_lut_LUT[406] = 16'd161;
        inv_lut_LUT[407] = 16'd161;
        inv_lut_LUT[408] = 16'd161;
        inv_lut_LUT[409] = 16'd160;
        inv_lut_LUT[410] = 16'd160;
        inv_lut_LUT[411] = 16'd159;
        inv_lut_LUT[412] = 16'd159;
        inv_lut_LUT[413] = 16'd159;
        inv_lut_LUT[414] = 16'd158;
        inv_lut_LUT[415] = 16'd158;
        inv_lut_LUT[416] = 16'd158;
        inv_lut_LUT[417] = 16'd157;
        inv_lut_LUT[418] = 16'd157;
        inv_lut_LUT[419] = 16'd156;
        inv_lut_LUT[420] = 16'd156;
        inv_lut_LUT[421] = 16'd156;
        inv_lut_LUT[422] = 16'd155;
        inv_lut_LUT[423] = 16'd155;
        inv_lut_LUT[424] = 16'd155;
        inv_lut_LUT[425] = 16'd154;
        inv_lut_LUT[426] = 16'd154;
        inv_lut_LUT[427] = 16'd153;
        inv_lut_LUT[428] = 16'd153;
        inv_lut_LUT[429] = 16'd153;
        inv_lut_LUT[430] = 16'd152;
        inv_lut_LUT[431] = 16'd152;
        inv_lut_LUT[432] = 16'd152;
        inv_lut_LUT[433] = 16'd151;
        inv_lut_LUT[434] = 16'd151;
        inv_lut_LUT[435] = 16'd151;
        inv_lut_LUT[436] = 16'd150;
        inv_lut_LUT[437] = 16'd150;
        inv_lut_LUT[438] = 16'd150;
        inv_lut_LUT[439] = 16'd149;
        inv_lut_LUT[440] = 16'd149;
        inv_lut_LUT[441] = 16'd149;
        inv_lut_LUT[442] = 16'd148;
        inv_lut_LUT[443] = 16'd148;
        inv_lut_LUT[444] = 16'd148;
        inv_lut_LUT[445] = 16'd147;
        inv_lut_LUT[446] = 16'd147;
        inv_lut_LUT[447] = 16'd147;
        inv_lut_LUT[448] = 16'd146;
        inv_lut_LUT[449] = 16'd146;
        inv_lut_LUT[450] = 16'd146;
        inv_lut_LUT[451] = 16'd145;
        inv_lut_LUT[452] = 16'd145;
        inv_lut_LUT[453] = 16'd145;
        inv_lut_LUT[454] = 16'd144;
        inv_lut_LUT[455] = 16'd144;
        inv_lut_LUT[456] = 16'd144;
        inv_lut_LUT[457] = 16'd143;
        inv_lut_LUT[458] = 16'd143;
        inv_lut_LUT[459] = 16'd143;
        inv_lut_LUT[460] = 16'd142;
        inv_lut_LUT[461] = 16'd142;
        inv_lut_LUT[462] = 16'd142;
        inv_lut_LUT[463] = 16'd142;
        inv_lut_LUT[464] = 16'd141;
        inv_lut_LUT[465] = 16'd141;
        inv_lut_LUT[466] = 16'd141;
        inv_lut_LUT[467] = 16'd140;
        inv_lut_LUT[468] = 16'd140;
        inv_lut_LUT[469] = 16'd140;
        inv_lut_LUT[470] = 16'd139;
        inv_lut_LUT[471] = 16'd139;
        inv_lut_LUT[472] = 16'd139;
        inv_lut_LUT[473] = 16'd139;
        inv_lut_LUT[474] = 16'd138;
        inv_lut_LUT[475] = 16'd138;
        inv_lut_LUT[476] = 16'd138;
        inv_lut_LUT[477] = 16'd137;
        inv_lut_LUT[478] = 16'd137;
        inv_lut_LUT[479] = 16'd137;
        inv_lut_LUT[480] = 16'd137;
        inv_lut_LUT[481] = 16'd136;
        inv_lut_LUT[482] = 16'd136;
        inv_lut_LUT[483] = 16'd136;
        inv_lut_LUT[484] = 16'd135;
        inv_lut_LUT[485] = 16'd135;
        inv_lut_LUT[486] = 16'd135;
        inv_lut_LUT[487] = 16'd135;
        inv_lut_LUT[488] = 16'd134;
        inv_lut_LUT[489] = 16'd134;
        inv_lut_LUT[490] = 16'd134;
        inv_lut_LUT[491] = 16'd133;
        inv_lut_LUT[492] = 16'd133;
        inv_lut_LUT[493] = 16'd133;
        inv_lut_LUT[494] = 16'd133;
        inv_lut_LUT[495] = 16'd132;
        inv_lut_LUT[496] = 16'd132;
        inv_lut_LUT[497] = 16'd132;
        inv_lut_LUT[498] = 16'd132;
        inv_lut_LUT[499] = 16'd131;
        inv_lut_LUT[500] = 16'd131;
        inv_lut_LUT[501] = 16'd131;
        inv_lut_LUT[502] = 16'd131;
        inv_lut_LUT[503] = 16'd130;
        inv_lut_LUT[504] = 16'd130;
        inv_lut_LUT[505] = 16'd130;
        inv_lut_LUT[506] = 16'd130;
        inv_lut_LUT[507] = 16'd129;
        inv_lut_LUT[508] = 16'd129;
        inv_lut_LUT[509] = 16'd129;
        inv_lut_LUT[510] = 16'd129;
        inv_lut_LUT[511] = 16'd128;
        inv_lut = inv_lut_LUT[in];
    end
endfunction

function [15:0] LUT_32word;
    input [4:0] in;
    reg [15:0] inv_lut[0:127];
    begin
        inv_lut[  0] = 16'd 7294; // 1/  8.984 ≈ 0.111304
        inv_lut[  1] = 16'd 2626; // 1/ 24.953 ≈ 0.040075
        inv_lut[  2] = 16'd 1601; // 1/ 40.922 ≈ 0.024437
        inv_lut[  3] = 16'd 1152; // 1/ 56.891 ≈ 0.017578
        inv_lut[  4] = 16'd  899; // 1/ 72.859 ≈ 0.013725
        inv_lut[  5] = 16'd  738; // 1/ 88.828 ≈ 0.011258
        inv_lut[  6] = 16'd  625; // 1/104.797 ≈ 0.009542
        inv_lut[  7] = 16'd  543; // 1/120.766 ≈ 0.008281
        inv_lut[  8] = 16'd  479; // 1/136.734 ≈ 0.007313
        inv_lut[  9] = 16'd  429; // 1/152.703 ≈ 0.006549
        inv_lut[ 10] = 16'd  389; // 1/168.672 ≈ 0.005929
        inv_lut[ 11] = 16'd  355; // 1/184.641 ≈ 0.005416
        inv_lut[ 12] = 16'd  327; // 1/200.609 ≈ 0.004985
        inv_lut[ 13] = 16'd  303; // 1/216.578 ≈ 0.004617
        inv_lut[ 14] = 16'd  282; // 1/232.547 ≈ 0.004300
        inv_lut[ 15] = 16'd  264; // 1/248.516 ≈ 0.004024
        inv_lut[ 16] = 16'd  248; // 1/264.484 ≈ 0.003781
        inv_lut[ 17] = 16'd  234; // 1/280.453 ≈ 0.003566
        inv_lut[ 18] = 16'd  221; // 1/296.422 ≈ 0.003374
        inv_lut[ 19] = 16'd  210; // 1/312.391 ≈ 0.003201
        inv_lut[ 20] = 16'd  200; // 1/328.359 ≈ 0.003045
        inv_lut[ 21] = 16'd  190; // 1/344.328 ≈ 0.002904
        inv_lut[ 22] = 16'd  182; // 1/360.297 ≈ 0.002775
        inv_lut[ 23] = 16'd  174; // 1/376.266 ≈ 0.002658
        inv_lut[ 24] = 16'd  167; // 1/392.234 ≈ 0.002549
        inv_lut[ 25] = 16'd  161; // 1/408.203 ≈ 0.002450
        inv_lut[ 26] = 16'd  155; // 1/424.172 ≈ 0.002358
        inv_lut[ 27] = 16'd  149; // 1/440.141 ≈ 0.002272
        inv_lut[ 28] = 16'd  144; // 1/456.109 ≈ 0.002192
        inv_lut[ 29] = 16'd  139; // 1/472.078 ≈ 0.002118
        inv_lut[ 30] = 16'd  134; // 1/488.047 ≈ 0.002049
        inv_lut[ 31] = 16'd  130; // 1/504.016 ≈ 0.001984
        LUT_32word = inv_lut[in];
    end
endfunction

function [15:0] inv_Newton;  // Q0.16 output
    input [8:0] in;
    reg [15:0] x0, x1, x2;
    reg [24:0] mult_temp;     // Q9.16
    begin
        // 初始值：查表
        x0 = LUT_32word(in[8:4]);   // <-- 改這裡

        // 第一次迭代
        mult_temp = in * x0;                 // Q9.16
        x1 = x0 * ((2<<16) - (mult_temp >> 0)) >> 16;  // Newton step

        // 第二次迭代
        mult_temp = in * x1;                 // Q9.16
        x2 = x1 * ((2<<16) - (mult_temp >> 0)) >> 16;  // Newton step

        inv_Newton = x2;
    end
endfunction

integer i;
reg [8:0] a;
initial
begin
    for (i = 0; i < 20; i = i + 1)
    begin
        a = i * 5 +1;
        $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
        $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));
    end

    // a = 1;
    // $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
    // $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));

    // a = 6;
    // $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
    // $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));

    // a = 9;
    // $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
    // $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));

    // a = 40;
    // $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
    // $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));

    // a = 175;
    // $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
    // $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));

    // a = 300;
    // $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
    // $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));

    // a = 511;
    // $display("Input: %d (Q9.0), Inverse (LUT)   : %d (Q0.16)", a, inv_lut(a));
    // $display("Input: %d (Q9.0), Inverse (Newton): %d (Q0.16)", a, inv_Newton(a));

    $finish;

end
endmodule



