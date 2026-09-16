`timescale 1ns/1ps
`define M 128
`define K 256
`define N 128

`define CYCLE 6.0
`define HALF_CYCLE (`CYCLE/2)
`define RST_DELAY 10
`define MAX_CYCEL_BASE 5000

`define SDFFILE "../02_SYN/Netlist/core_syn.sdf"
`define SDFFILE_APR "../05_APR/Netlist/core_apr.sdf"


`define NEED_SCALE 1'b1
`define NEED_BIAS 1'b1
`define NEED_RELU 1'b0

`ifdef int4_vsq
`define FSDB "core_int4_vsq.fsdb"
`define MAX_CYCLE `MAX_CYCEL_BASE
`define MODE 2'b00
`define WIDTH 4
`define VECTOR_SIZE 64
`define A_FILE "../00_TESTBED/test_vectors/A_int.txt"
`define B_FILE "../00_TESTBED/test_vectors/B_int.txt"
`define A_SCALEFILE "../00_TESTBED/test_vectors/A_scale.txt"
`define B_SCALEFILE "../00_TESTBED/test_vectors/B_scale.txt"
`define C_FILE "../00_TESTBED/test_vectors/C_24bit.txt"
`define C_scaled_Q24_16 "../00_TESTBED/test_vectors/C_scaled_Q24_16.txt"
`define AB_SCALE "../00_TESTBED/test_vectors/AB_global_scale_Q0_16.txt"
`define BIAS_FILE "../00_TESTBED/test_vectors/bias_Q3_5.txt"
`define C_BIASED "../00_TESTBED/test_vectors/C_relued_Q24_16.txt"
`define C_TRUNCATED "../00_TESTBED/test_vectors/C_truncated_Q7_9.txt"
`define C_VECTORMAX "../00_TESTBED/test_vectors/C_vector_max_uQ7_9.txt"
`define C_QUANTIZED "../00_TESTBED/test_vectors/C_int.txt"
`define C_QUANTIZED_SCALE_FACTOR "../00_TESTBED/test_vectors/C_quant_scale_factor.txt"
`define C_SOFTMAX "../00_TESTBED/test_vectors/C_softmax_uQ0_16.txt"

`elsif int4
`define FSDB "core_int4.fsdb"
`define MAX_CYCLE `MAX_CYCEL_BASE
`define MODE 2'b01
`define WIDTH 4
`define VECTOR_SIZE 64
`define A_FILE "../00_TESTBED/test_vectors_int4/A_int.txt"
`define B_FILE "../00_TESTBED/test_vectors_int4/B_int.txt"
`define C_FILE "../00_TESTBED/test_vectors_int4/C_24bit.txt"
`define A_SCALEFILE ""
`define B_SCALEFILE ""
`define C_scaled_Q24_16 "../00_TESTBED/test_vectors_int4/C_scaled_Q24_16.txt"
`define AB_SCALE "../00_TESTBED/test_vectors_int4/AB_global_scale_Q0_16.txt"
`define BIAS_FILE "../00_TESTBED/test_vectors_int4/bias_Q3_5.txt"
`define C_BIASED "../00_TESTBED/test_vectors_int4/C_relued_Q24_16.txt"
`define C_TRUNCATED "../00_TESTBED/test_vectors_int4/C_truncated_Q7_9.txt"
`define C_VECTORMAX "../00_TESTBED/test_vectors_int4/C_vector_max_uQ7_9.txt"
`define C_QUANTIZED "../00_TESTBED/test_vectors_int4/C_int.txt"
`define C_QUANTIZED_SCALE_FACTOR ""
`define C_SOFTMAX "../00_TESTBED/test_vectors_int4/C_softmax_uQ0_16.txt"


       `elsif int8
`define FSDB "core_int8.fsdb"
`define MAX_CYCLE `MAX_CYCEL_BASE * 2
`define MODE 2'b10
`define WIDTH 8
`define VECTOR_SIZE 32
`define A_FILE "../00_TESTBED/test_vectors_int8/A_int.txt"
`define B_FILE "../00_TESTBED/test_vectors_int8/B_int.txt"
`define C_FILE "../00_TESTBED/test_vectors_int8/C_24bit.txt"
`define A_SCALEFILE ""
`define B_SCALEFILE ""
`define C_scaled_Q24_16 "../00_TESTBED/test_vectors_int8/C_scaled_Q24_16.txt"
`define AB_SCALE "../00_TESTBED/test_vectors_int8/AB_global_scale_Q0_16.txt"
`define BIAS_FILE "../00_TESTBED/test_vectors_int8/bias_Q3_5.txt"
`define C_BIASED "../00_TESTBED/test_vectors_int8/C_relued_Q24_16.txt"
`define C_TRUNCATED "../00_TESTBED/test_vectors_int8/C_truncated_Q7_9.txt"
`define C_VECTORMAX "../00_TESTBED/test_vectors_int8/C_vector_max_uQ7_9.txt"
`define C_QUANTIZED "../00_TESTBED/test_vectors_int8/C_int.txt"
`define C_QUANTIZED_SCALE_FACTOR ""
`define C_SOFTMAX "../00_TESTBED/test_vectors_int8/C_softmax_uQ0_16.txt"

`else
`define FSDB "core_int4_vsq.fsdb"
`define MAX_CYCLE `MAX_CYCEL_BASE
`define MODE 2'b00
`define WIDTH 4
`define VECTOR_SIZE 64
`define A_FILE "../00_TESTBED/test_vectors/A_int.txt"
`define B_FILE "../00_TESTBED/test_vectors/B_int.txt"
`define A_SCALEFILE "../00_TESTBED/test_vectors/A_scale.txt"
`define B_SCALEFILE "../00_TESTBED/test_vectors/B_scale.txt"
`define C_FILE "../00_TESTBED/test_vectors/C_24bit.txt"
`define C_scaled_Q24_16 "../00_TESTBED/test_vectors/C_scaled_Q24_16.txt"
`define AB_SCALE "../00_TESTBED/test_vectors/AB_global_scale_Q0_16.txt"
`define BIAS_FILE "../00_TESTBED/test_vectors/bias_Q3_5.txt"
`define C_BIASED "../00_TESTBED/test_vectors/C_relued_Q24_16.txt"
`define C_TRUNCATED "../00_TESTBED/test_vectors/C_truncated_Q7_9.txt"
`define C_VECTORMAX "../00_TESTBED/test_vectors/C_vector_max_uQ7_9.txt"
`define C_QUANTIZED "../00_TESTBED/test_vectors/C_int.txt"
`define C_QUANTIZED_SCALE_FACTOR "../00_TESTBED/test_vectors/C_quant_scale_factor.txt"
`define C_SOFTMAX "../00_TESTBED/test_vectors/C_softmax_uQ0_16.txt"
`endif

       module testbed ();

//============================================================
// 矩陣參數
//============================================================
parameter M = `M;
parameter K = `K;
parameter N = `N;
parameter VECTOR_SIZE_int4 = 64; // VS
parameter VECTOR_SIZE_int8 = 32; // VS
parameter VECTOR_LANES = 16; // VL
parameter ACC_DEPTH = 16;   // AD
parameter DATA_WIDTH_int4 = 4;   // INT4
parameter DATA_WIDTH_int8 = 8;   // INT4
integer i, j;

// SDF Annotate
`ifdef SDF
initial
    $sdf_annotate(`SDFFILE, u_core);
`elsif SDF_POST
       initial
           $sdf_annotate(`SDFFILE_APR, u_core);
`endif

// ============================================================
// clock, reset Signals
// ============================================================
reg i_clk;
reg i_rst_n;
reg i_valid;

initial
    i_clk = 1'b0;
always #(`HALF_CYCLE) i_clk = ~i_clk;

initial
begin
    i_valid = 1'b0;
    i_rst_n = 1'b0;

    // repeat(2) @(negedge i_clk);
    // i_rst_n = 1'b0;

    repeat(`RST_DELAY) @(negedge i_clk);
    i_rst_n = 1'b1;

    repeat(2) @(negedge i_clk);
    i_valid = 1'b1;

    # (`MAX_CYCLE * `CYCLE );
    check_results();

    #(`CYCLE *5);
    $display("=========================================");
    $display("Stimulation cycle time: %4f ns", `CYCLE);
    $display("Error: Reached Max Cycle Limit");
    $display("=========================================");

    $finish;
end

// ============================================================
// Wavaform Dump fsdb
// ============================================================
initial
begin
    $fsdbDumpfile(`FSDB);
    // $fsdbDumpvars(0, testbed, "+mda");
    // $fsdbDumpvars(testbed);
    $fsdbDumpvars(0, testbed);
    // $fsdbDumpvars(0, testbed.u_core.u_mac, "+mda");   //只dump MAC模組內部訊號
end

//============================================================
// 記憶體
//============================================================
reg signed [`WIDTH -1 :0] mem_A [0 : M*K - 1];
reg signed [`WIDTH -1 :0] mem_B [0 : K*N - 1];
reg [8 -1 :0] mem_A_scale [0 : M*K/VECTOR_SIZE_int4 - 1];
reg [8 -1 :0] mem_B_scale [0 : N*K/VECTOR_SIZE_int4 - 1];
// C_24bit Golden Result
reg signed [24 -1 :0] mem_C_24bit_golden    [0 : M*N - 1];
reg signed [24 -1 :0] mem_C_24bit           [0 : M*N - 1];
// C_scaled Golden Result
reg signed [40 -1 :0] mem_C_scaled_golden   [0 : M*N - 1];
reg signed [40 -1 :0] mem_C_scaled          [0 : M*N - 1];
reg unsigned [16 -1 :0] mem_AB_scale        [0 : 0];
// C_biased Golden Result (內含Relu)
reg signed [40 -1 :0] mem_C_biased_golden   [0 : M*N - 1];
reg signed [40 -1 :0] mem_C_biased          [0 : M*N - 1];
reg signed [8 -1 :0]  mem_bias              [0 : N - 1];
// C_truncated Golden Result
reg signed [16 -1 :0] mem_C_truncated_golden   [0 : M*N - 1];
reg signed [16 -1 :0] mem_C_truncated          [0 : M*N - 1];
// C_vectomax Golden Result
reg unsigned [16 -1 :0] mem_C_vectormax_golden   [0 : M* N/`VECTOR_SIZE - 1];
reg unsigned [16 -1 :0] mem_C_vectormax          [0 : M* N/`VECTOR_SIZE - 1];
// C_quantized Golden Result
reg signed [`WIDTH -1 :0] mem_C_quantized_golden   [0 : M*N];
reg signed [`WIDTH -1 :0] mem_C_quantized          [0 : M*N];
// C_int4_vsq_scale_factor Golden Result
reg unsigned [8 -1 :0] mem_C_quantized_scale_factor_golden   [0 : M* N/`VECTOR_SIZE - 1];
reg unsigned [8 -1 :0] mem_C_quantized_scale_factor          [0 : M* N/`VECTOR_SIZE - 1];
// C_softmax Golden Result
reg unsigned [16 -1 :0] mem_C_softmax_golden   [0 : M*N];
reg unsigned [16 -1 :0] mem_C_softmax          [0 : M*N];

initial
begin
    // $readmemh 會自動忽略換行，依照順序填入陣列
    $readmemh(`A_FILE, mem_A);
    $readmemh(`B_FILE, mem_B);
    $readmemh(`A_SCALEFILE, mem_A_scale);
    $readmemh(`B_SCALEFILE, mem_B_scale);
    $readmemh(`C_FILE, mem_C_24bit_golden);
    $readmemh(`C_scaled_Q24_16, mem_C_scaled_golden);
    $readmemh(`AB_SCALE, mem_AB_scale);
    $readmemh(`BIAS_FILE, mem_bias);
    $readmemh(`C_BIASED, mem_C_biased_golden);
    $readmemh(`C_TRUNCATED, mem_C_truncated_golden);
    $readmemh(`C_VECTORMAX, mem_C_vectormax_golden);
    $readmemh(`C_QUANTIZED, mem_C_quantized_golden);
    $readmemh(`C_QUANTIZED_SCALE_FACTOR, mem_C_quantized_scale_factor_golden);
    $readmemh(`C_SOFTMAX, mem_C_softmax_golden);

    // 檢查一下有沒有讀進去, 輸出可以讀的矩陣形式
    display_readmemh();
    $display("=========================================");
    $display("= Simulation Cycle time: %4f ns    =", `CYCLE);
    $display("= Simulation Max Cycle: %0d cycles     =", `MAX_CYCLE);
    $display("= Mode: %b                            =", `MODE);
    $display("=========================================");

    for (i = 0; i < M*N; i = i + 1)
    begin
        mem_C_24bit[i] = 32'hffff_ffff;
        mem_C_scaled[i] = 32'hffff_ffff;
        mem_C_biased[i] = 32'hffff_ffff;
        mem_C_truncated[i] = 32'hffff_ffff;
        mem_C_quantized[i] = 32'hffff_ffff;
        mem_C_quantized_scale_factor[i] = 32'hffff_ffff;
        mem_C_vectormax[i] = 32'hffff_ffff;
        mem_C_softmax[i] = 32'hffff_ffff;
    end
end


// ============================================================
// Main
// ============================================================
// -----------------------------------------------------------
// AB Buffer
// -----------------------------------------------------------
reg [`WIDTH *VECTOR_LANES *`VECTOR_SIZE -1 :0]  i_A;
reg [`WIDTH *`VECTOR_SIZE -1 :0]                i_B;
reg [8* VECTOR_LANES -1 :0]                     i_A_scale;
reg [8 -1 :0]                                   i_B_scale;


// -----------------------------------------------------------
// MAC and ACC Result Collection
// -----------------------------------------------------------
reg mac_done;
wire acc_valid;
wire acc_ready;
wire [24 *VECTOR_LANES *ACC_DEPTH -1 :0] o_acc;
wire o_acc_last_vector;
// -----------------------------------------------------------
// PPU - scale
// -----------------------------------------------------------
reg scale_done;
wire o_scale_valid;
wire [640 -1 :0] o_scale;
// -----------------------------------------------------------
// PPU - bias
// -----------------------------------------------------------
reg bias_done;
reg [8 -1 :0] i_bias;
wire o_biased_valid;
wire [640 -1 :0] o_biased;
// -----------------------------------------------------------
// PPU - truncate
// -----------------------------------------------------------
reg truncate_done;
wire o_truncated_valid;
wire [256 -1 :0] o_truncated;
// -----------------------------------------------------------
// PPU - vectormax
// -----------------------------------------------------------
reg vectormax_done;
wire [256 -1 :0] o_vectormax;
wire o_vectormax_valid;
// -----------------------------------------------------------
// PPU - quantize
// -----------------------------------------------------------
reg quantize_done;
wire [8 *16 -1 :0] o_quantized;
wire o_quantized_valid;
reg scale_factor_done;
wire [8 -1 :0] o_scale_factor;
wire o_scale_factor_valid;
// -----------------------------------------------------------
// softmax
// -----------------------------------------------------------
reg softmax_done;
wire [16 *16 -1 :0] o_softmax;
wire o_softmax_valid;

always @(negedge i_clk)
begin
    // ----------------------------------------------------------
    // 輸入資料 (即A B buffer) 使用 "<=" 非阻塞賦值, 模擬flip-flop行為, 正確輸入資料
    // ----------------------------------------------------------
    input_data();
    input_bias();
end
always @(negedge i_clk)
begin
    // ----------------------------------------------------------
    // 收集結果 使用 "=" 賦值, 正確收集資料
    // ----------------------------------------------------------
    # (`CYCLE * 0.25);

    collect_acc_result();
    collect_scaled_result();
    collect_biased_result();
    collect_truncated_result();
    if (`MODE == 2'b00)
    begin
        collect_vectormax_result();
        collect_scale_factor_result();
    end
    collect_quantized_result();
    collect_softmax_result();
end

// ==============================================================
// 結果檢查
// ==============================================================
integer mac_start_time, mac_end_time, mac_cycle;
integer scale_start_time, scale_end_time, scale_cycle;
integer bias_start_time, bias_end_time, bias_cycle;
integer truncate_start_time, truncate_end_time, truncate_cycle;
integer vectormax_start_time, vectormax_end_time, vectormax_cycle;
integer quantize_start_time, quantize_end_time, quantize_cycle;
integer softmax_start_time, softmax_end_time, softmax_cycle;
initial
begin
    wait (i_valid);
    mac_start_time = $time;

    wait (mac_done);
    mac_end_time = $time;
    scale_start_time = $time;
    bias_start_time = $time;
    truncate_start_time = $time;
    vectormax_start_time = $time;
    quantize_start_time = $time;
    softmax_start_time = $time;

    wait (scale_done);
    scale_end_time = $time;

    wait (bias_done);
    bias_end_time = $time;

    wait (truncate_done);
    truncate_end_time = $time;

    if (`MODE == 2'b00)
    begin
        wait (vectormax_done);
        vectormax_end_time = $time;
    end

    wait (quantize_done);
    quantize_end_time = $time;

    wait (softmax_done);
    softmax_end_time = $time;

    # (`CYCLE * 10);
    check_results();

    # (`CYCLE);
    // 計算時間
    mac_cycle = (mac_end_time - mac_start_time) / `CYCLE;
    scale_cycle = (scale_end_time - scale_start_time) / `CYCLE;
    bias_cycle = (bias_end_time - bias_start_time) / `CYCLE;
    truncate_cycle = (truncate_end_time - truncate_start_time) / `CYCLE;
    vectormax_cycle = (vectormax_end_time - vectormax_start_time) / `CYCLE;
    quantize_cycle = (quantize_end_time - quantize_start_time) / `CYCLE;
    softmax_cycle = (softmax_end_time - softmax_start_time) / `CYCLE;
    $display("Stimulation cycle time: %4f ns", `CYCLE);
    $display("MAC cycles:   %0d cycles, Time: %0d ns", mac_cycle, mac_end_time - mac_start_time);
    $display("Scale cycles: %0d cycles, Time: %0d ns", scale_cycle, scale_end_time - scale_start_time);
    $display("Bias cycles:  %0d cycles, Time: %0d ns", bias_cycle, bias_end_time - bias_start_time);
    $display("Truncate cycles:  %0d cycles, Time: %0d ns", truncate_cycle, truncate_end_time - truncate_start_time);
    if (`MODE == 2'b00)
        $display("Vectormax cycles:  %0d cycles, Time: %0d ns", vectormax_cycle, vectormax_end_time - vectormax_start_time);
    $display("Quantize cycles:  %0d cycles, Time: %0d ns", quantize_cycle, quantize_end_time - quantize_start_time);
    $display("Softmax cycles:  %0d cycles, Time: %0d ns", softmax_cycle, softmax_end_time - softmax_start_time);
    $display("=========================================");
    $finish;
end

// ============================================================
// DUT Instantiation
// ============================================================
core #(.M(M),
       .K(K),
       .N(N),
       .VS_int4(VECTOR_SIZE_int4),
       .VS_int8(VECTOR_SIZE_int8),
       .VL(VECTOR_LANES),
       .AD(ACC_DEPTH),
       .WIDTH_int4(DATA_WIDTH_int4),
       .WIDTH_int8(DATA_WIDTH_int8),
       .GLOBAL_MAX(64),
       .LUT_SIZE(512)
      ) u_core (
         .i_clk(i_clk),
         .i_rst_n(i_rst_n),
         .i_valid(i_valid),
         .i_mode(`MODE),
         //-------------------------------------------
         // for MAC and ACC modules
         //-------------------------------------------
         .i_A(i_A),
         .i_B(i_B),
         .i_A_scale(i_A_scale),
         .i_B_scale(i_B_scale),
         .o_acc_ready(acc_ready),
         .o_acc_valid(acc_valid),
         .o_acc_last_vector(o_acc_last_vector),
         .o_acc(o_acc),
         //-------------------------------------------
         // for PPU module
         //-------------------------------------------
         .i_need_scale(`NEED_SCALE),
         .i_need_bias(`NEED_BIAS),
         .i_need_relu(`NEED_RELU),
         // for scale
         .i_ab_scale(mem_AB_scale[0]),
         .o_scale_valid(o_scale_valid),
         .o_scale(o_scale),
         // for bias
         .i_bias(i_bias),
         .o_biased(o_biased),
         .o_biased_valid(o_biased_valid),
         // for truncate
         .o_truncated(o_truncated),
         .o_truncated_valid(o_truncated_valid),
         // for vectormax
         .o_vectormax(o_vectormax),
         .o_vectormax_valid(o_vectormax_valid),
         // for quantize
         .o_scale_factor(o_scale_factor),
         .o_scale_factor_valid(o_scale_factor_valid),
         .o_quantized(o_quantized),
         .o_quantized_valid(o_quantized_valid),
         // for softmax
         .o_softmax(o_softmax),
         .o_softmax_valid(o_softmax_valid)
     );



// ============================================================
// Counting clock cycles
// ============================================================
reg [31:0] cycle_count;
always @(posedge i_clk or negedge i_rst_n)
begin
    if (!i_rst_n)
        cycle_count <= 0;
    else
        cycle_count <= cycle_count + 1;

    if (cycle_count[13 :0] == 14'b1111_1111_1111_11)
        $display("Still running..., current cycle count: %0d", cycle_count);
end


// ============================================================
// Main Task
// ============================================================
task input_data;
    reg [9 :0] ad_cnt;
    reg [9 :0] vector_cnt;
    reg [9 :0] n_cnt;   // 看到第幾個N chunk了, N/AD是N chunk的總數
    reg [9 :0] m_cnt;   // 看到第幾個M chunk了, M/VL是M chunk的總數
    begin
        if (!i_valid)
        begin
            i_A <= 0;
            i_B <= 0;
            i_A_scale <= 0;
            i_B_scale <= 0;
            ad_cnt = 0;
            vector_cnt = 0;
            n_cnt = 0;
            m_cnt = 0;
        end
        else
        begin
            // display input data for debug
            // if (ad_cnt <= 5 && vector_cnt == 0 && n_cnt == 0 && m_cnt == 0)
            //     display_input_data();

            for (j = 0; j < VECTOR_LANES; j = j + 1)
            begin
                // (0, 0)的資料在i_A的最低位元
                for (i = 0; i < `VECTOR_SIZE; i = i + 1)
                begin
                    i_A[(`WIDTH *`VECTOR_SIZE *j) +(i*`WIDTH) +: `WIDTH] <=
                       mem_A[(m_cnt *K *VECTOR_LANES) + (vector_cnt *`VECTOR_SIZE)  +j*K +(i) ];
                end
            end
            for (j = 0; j < `VECTOR_SIZE; j = j + 1)
            begin
                i_B[`WIDTH *j +: `WIDTH] <=
                   mem_B[(n_cnt *ACC_DEPTH) + (ad_cnt) + (vector_cnt *N *`VECTOR_SIZE) + (j *N)];
            end
            for (j = 0; j < VECTOR_LANES; j = j + 1)
            begin
                i_A_scale[8*j +: 8] <=
                         mem_A_scale[(m_cnt *K /VECTOR_SIZE_int4 *VECTOR_LANES) + (vector_cnt) + (j *K /VECTOR_SIZE_int4)];
            end
            i_B_scale <= mem_B_scale[(n_cnt *ACC_DEPTH) + (ad_cnt) + (vector_cnt *N)];

            // ----------------------------------------------------------
            // INPUT 計數器更新
            // ----------------------------------------------------------
            ad_cnt <= ad_cnt + 1;
            if (ad_cnt == ACC_DEPTH -1)
            begin
                ad_cnt <= 0;
                vector_cnt <= vector_cnt + 1;
                if (vector_cnt == K /`VECTOR_SIZE -1)
                begin
                    vector_cnt <= 0;
                    n_cnt <= n_cnt + 1;
                    if (n_cnt == N /ACC_DEPTH -1)
                    begin
                        n_cnt <= 0;
                        m_cnt <= m_cnt + 1;
                        if (m_cnt == M /VECTOR_LANES -1)
                        begin
                            // 測資輸入完成
                            m_cnt <= 0;
                            $display("=========================================");
                            $display("Input data Complete!");
                            $display("=========================================");
                        end
                    end
                end
            end
        end
    end
endtask
task collect_acc_result;
    integer output_n_cnt;
    integer output_m_cnt;
    begin
        if (!i_rst_n)
        begin
            output_n_cnt = 0;
            output_m_cnt = 0;
            mac_done = 1'b0;
        end
        else
        begin
            if (acc_valid)
            begin
                for (i = 0; i < VECTOR_LANES; i = i + 1)
                begin
                    for (j = 0; j < ACC_DEPTH; j = j + 1)
                    begin
                        mem_C_24bit[(output_m_cnt *VECTOR_LANES *N) + (output_n_cnt *ACC_DEPTH) + i*N + j] =
                                   o_acc[24 *ACC_DEPTH *i + 24 *j +: 24];
                    end
                end

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                output_n_cnt = output_n_cnt + 1;
                if (output_n_cnt == N /ACC_DEPTH)
                begin
                    output_n_cnt = 0;
                    output_m_cnt = output_m_cnt + 1;
                    if (output_m_cnt == M /VECTOR_LANES)
                    begin
                        output_m_cnt = 0;
                        mac_done = 1'b1;
                        $display("ACC Collection Complete!");
                        $display("=========================================");
                    end
                end
            end
        end

    end
endtask
task check_acc_result;
    integer err_cnt;
    begin
        err_cnt = 0;
        $display("");
        $display("ACC Result Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N; j = j + 1)
            begin
                if (mem_C_24bit[i*N + j] !== mem_C_24bit_golden[i*N + j])
                begin
                    $display("Error at C[%0d][%0d]: DUT=%d, GOLDEN=%d",
                             i, j, $signed(mem_C_24bit[i*N + j]), $signed(mem_C_24bit_golden[i*N + j]));
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt == 0)
        begin
            $display("=========================================");
            $display("=      ACC results are correct! :)      =");
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end

        else
        begin
            $display("ACC results %0d errors found! :(", err_cnt);
            $display("=========================================");
        end


    end
endtask

task collect_scaled_result;
    integer output_n_cnt;
    integer output_m_cnt;
    begin
        if (!i_rst_n)
        begin
            output_n_cnt = 0;
            output_m_cnt = 0;
            scale_done = 1'b0;
        end
        else
        begin
            if (o_scale_valid)
            begin
                for (i = 0; i <VECTOR_LANES; i = i + 1)
                begin
                    mem_C_scaled[(output_m_cnt *VECTOR_LANES *N) + (output_n_cnt) + i *N] =
                                o_scale[40 *i +: 40];
                end

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                output_n_cnt = output_n_cnt + 1;
                if (output_n_cnt == N)
                begin
                    output_n_cnt = 0;
                    output_m_cnt = output_m_cnt + 1;
                    if (output_m_cnt == M /VECTOR_LANES)
                    begin
                        output_m_cnt = 0;
                        scale_done = 1'b1;
                        $display("Scaled Collection Complete!");
                        $display("=========================================");
                    end
                end
            end
        end
    end
endtask
task check_scaled_result;
    integer err_cnt;
    begin
        err_cnt = 0;
        $display("");
        $display("Scaled Result Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N; j = j + 1)
            begin
                if (mem_C_scaled[i*N + j] !== mem_C_scaled_golden[i*N + j])
                begin
                    $display("Error at C_scaled[%0d][%0d]: DUT=%d, GOLDEN=%d",
                             i, j, $signed(mem_C_scaled[i*N + j]), $signed(mem_C_scaled_golden[i*N + j]));
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt == 0)
        begin
            $display("=========================================");
            $display("=   Scaled results are correct! :)      =");
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end

        else
        begin
            $display("Scaled results %0d errors found! :(", err_cnt);
            $display("=========================================");
        end
    end
endtask

task input_bias;
    integer n_cnt;
    begin
        if (!i_rst_n)
        begin
            i_bias <= 0;
            n_cnt <= 0;
        end
        else
        begin
            if (o_scale_valid)   // 在scale valid的時候輸入bias, 這樣剛好在bias valid的時候bias已經準備好了
            begin
                i_bias <= mem_bias[n_cnt];

                n_cnt <= n_cnt + 1;
                if (n_cnt == N -1)
                    n_cnt <= 0;
            end
        end
    end
endtask
task collect_biased_result;
    integer output_n_cnt;
    integer output_m_cnt;
    begin
        if (!i_rst_n)
        begin
            output_n_cnt = 0;
            output_m_cnt = 0;
            bias_done = 1'b0;
        end
        else
        begin
            if (o_biased_valid)
            begin
                for (i = 0; i <VECTOR_LANES; i = i + 1)
                begin
                    mem_C_biased[(output_m_cnt *VECTOR_LANES *N) + (output_n_cnt) + i *N] =
                                o_biased[40 *i +: 40];
                end

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                output_n_cnt = output_n_cnt + 1;
                if (output_n_cnt == N)
                begin
                    output_n_cnt = 0;
                    output_m_cnt = output_m_cnt + 1;
                    if (output_m_cnt == M /VECTOR_LANES)
                    begin
                        output_m_cnt = 0;
                        bias_done = 1'b1;
                        $display("Biased Collection Complete!");
                        $display("=========================================");
                    end
                end
            end
        end
    end
endtask
task check_biased_result;
    integer err_cnt;
    begin
        err_cnt = 0;
        $display("");
        $display("Biased Result Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N; j = j + 1)
            begin
                if (mem_C_biased[i*N + j] !== mem_C_biased_golden[i*N + j])
                begin
                    $display("Error at C_biased[%0d][%0d]: DUT=%d, GOLDEN=%d",
                             i, j, $signed(mem_C_biased[i*N + j]), $signed(mem_C_biased_golden[i*N + j]));
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt == 0)
        begin
            $display("=========================================");
            $display("= Biased(ReLU) results are correct! :)  =");
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end

        else
        begin
            $display("Biased results %0d errors found! :(", err_cnt);
            $display("=========================================");
        end
    end
endtask

task collect_truncated_result;
    integer output_n_cnt;
    integer output_m_cnt;
    begin
        if (!i_rst_n)
        begin
            output_n_cnt = 0;
            output_m_cnt = 0;
            truncate_done = 1'b0;
        end
        else
        begin
            if (o_truncated_valid)
            begin
                for (i = 0; i <VECTOR_LANES; i = i + 1)
                begin
                    mem_C_truncated[(output_m_cnt *VECTOR_LANES *N) + (output_n_cnt) + i *N] =
                                   o_truncated[16 *i +: 16];
                end

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                output_n_cnt = output_n_cnt + 1;
                if (output_n_cnt == N)
                begin
                    output_n_cnt = 0;
                    output_m_cnt = output_m_cnt + 1;
                    if (output_m_cnt == M /VECTOR_LANES)
                    begin
                        output_m_cnt = 0;
                        truncate_done = 1'b1;
                        $display("Truncated Collection Complete!");
                        $display("=========================================");
                    end
                end
            end
        end
    end
endtask
task check_truncated_result;
    integer err_cnt;
    begin
        err_cnt = 0;
        $display("");
        $display("Truncated Result Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N; j = j + 1)
            begin
                if (mem_C_truncated[i*N + j] !== mem_C_truncated_golden[i*N + j])
                begin
                    $display("Error at C_truncated[%0d][%0d]: DUT=%d, GOLDEN=%d",
                             i, j, $signed(mem_C_truncated[i*N + j]), $signed(mem_C_truncated_golden[i*N + j]));
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt == 0)
        begin
            $display("=========================================");
            $display("= Truncated results are correct! :)     =");
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end

        else
        begin
            $display("Truncated results %0d errors found! :(", err_cnt);
            $display("=========================================");
        end
    end
endtask

task collect_vectormax_result;
    integer output_vector_cnt;
    integer output_m_cnt;
    begin
        if (!i_rst_n)
        begin
            output_vector_cnt = 0;
            output_m_cnt = 0;
            vectormax_done = 1'b0;
        end
        else
        begin
            if (o_vectormax_valid)
            begin
                for (i = 0; i <VECTOR_LANES; i = i + 1)
                begin
                    mem_C_vectormax[(output_m_cnt *VECTOR_LANES *N /`VECTOR_SIZE) + (output_vector_cnt) + i *N /`VECTOR_SIZE] =
                                   o_vectormax[16 *i +: 16];
                end

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                output_vector_cnt = output_vector_cnt + 1;
                if (output_vector_cnt == N /`VECTOR_SIZE)
                begin
                    output_vector_cnt = 0;
                    output_m_cnt = output_m_cnt + 1;
                    if (output_m_cnt == M /VECTOR_LANES)
                    begin
                        output_m_cnt = 0;
                        vectormax_done = 1'b1;
                        $display("Vectormax Collection Complete!");
                        $display("=========================================");
                    end
                end
            end
        end
    end
endtask
task check_vectormax_result;
    integer err_cnt;
    begin
        err_cnt = 0;
        $display("");
        $display("Vectormax Result Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N /`VECTOR_SIZE; j = j + 1)
            begin
                if (mem_C_vectormax[i*N /`VECTOR_SIZE + j] !== mem_C_vectormax_golden[i*N /`VECTOR_SIZE + j])
                begin
                    $display("Error at C_vectormax[%0d][%0d]: DUT=%d, GOLDEN=%d",
                             i, j, $signed(mem_C_vectormax[i*N /`VECTOR_SIZE + j]), $signed(mem_C_vectormax_golden[i*N /`VECTOR_SIZE + j]));
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt == 0)
        begin
            $display("=========================================");
            $display("= Vectormax results are correct! :)     =");
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end

        else
        begin
            $display("Vectormax results %0d errors found! :(", err_cnt);
            $display("=========================================");
        end
    end
endtask

task collect_scale_factor_result;
    integer output_vl_cnt;
    integer output_vector_cnt;
    integer output_m_cnt;
    begin
        if (!i_rst_n)
        begin
            output_vl_cnt = 0;
            output_vector_cnt = 0;
            output_m_cnt = 0;
            scale_factor_done = 1'b0;
        end
        else
        begin
            if (o_scale_factor_valid)
            begin
                mem_C_quantized_scale_factor[(output_m_cnt *VECTOR_LANES * `N/ `VECTOR_SIZE) + output_vector_cnt + output_vl_cnt *(`N/ `VECTOR_SIZE)] = o_scale_factor;

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                output_vl_cnt = output_vl_cnt + 1;
                if (output_vl_cnt == VECTOR_LANES)
                begin
                    output_vl_cnt = 0;
                    output_vector_cnt = output_vector_cnt + 1;
                    if (output_vector_cnt == `N /`VECTOR_SIZE)
                    begin
                        output_vector_cnt = 0;
                        output_m_cnt = output_m_cnt + 1;
                        if (output_m_cnt == M /VECTOR_LANES)
                        begin
                            output_m_cnt = 0;
                            scale_factor_done = 1'b1;
                            $display("Quantized Scale Factor Collection Complete!");
                            $display("=========================================");
                        end
                    end
                end
            end
        end
    end
endtask
task check_scale_factor_result;
    integer err_cnt;
    begin
        err_cnt = 0;
        $display("");
        $display("Quantized Scale Factor Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N /`VECTOR_SIZE; j = j + 1)
            begin
                if (mem_C_quantized_scale_factor[i*N /`VECTOR_SIZE + j] !== mem_C_quantized_scale_factor_golden[i*N /`VECTOR_SIZE + j])
                begin
                    $display("Error at C_quantized_scale_factor[%0d][%0d]: DUT=%d, GOLDEN=%d",
                             i, j, mem_C_quantized_scale_factor[i*N /`VECTOR_SIZE + j], mem_C_quantized_scale_factor_golden[i*N /`VECTOR_SIZE + j]);
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt == 0)
        begin
            $display("=========================================");
            $display("= Quantized scale factors are correct!:)=");
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end

        else
        begin
            $display("Quantized scale factor results %0d errors found! :(", err_cnt);
            $display("=========================================");
        end
    end
endtask

task collect_quantized_result;
    integer n_count;
    integer m_count;
    begin
        if (!i_rst_n)
        begin
            n_count = 0;
            m_count = 0;
            quantize_done = 1'b0;
        end
        else
        begin
            if (o_quantized_valid)
            begin
                for (i = 0; i <VECTOR_LANES; i = i + 1)
                begin
                    if (`WIDTH == 8)
                        mem_C_quantized[(m_count *VECTOR_LANES *N) + (n_count) + i *N] =
                                       o_quantized[8 *i +: 8];
                    else // WIDTH ==4
                        mem_C_quantized[(m_count *VECTOR_LANES *N) + (n_count) + i *N] =
                                       o_quantized[4 *i +: 4];
                end

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                n_count = n_count + 1;
                if (n_count == N)
                begin
                    n_count = 0;
                    m_count = m_count + 1;
                    if (m_count == M /VECTOR_LANES)
                    begin
                        m_count = 0;
                        quantize_done = 1'b1;
                        $display("C quantize Collection Complete!");
                        $display("=========================================");
                    end
                end
            end
        end
    end
endtask
task check_quantized_result;
    integer err_cnt;
    integer huge_error;
    begin
        err_cnt = 0;
        huge_error = 0;
        $display("");
        $display("Quantized Result Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N; j = j + 1)
            begin
                if (mem_C_quantized[i*N + j] !== mem_C_quantized_golden[i*N + j])
                begin

                    if ($signed(mem_C_quantized[i*N + j] - mem_C_quantized_golden[i*N + j]) >= 2 ||
                            $signed(mem_C_quantized_golden[i*N + j] - mem_C_quantized[i*N + j]) >= 2)
                    begin
                        huge_error = huge_error + 1;
                        $display("Huge Error at C_quantized[%0d][%0d]: DUT=%d, GOLDEN=%d",
                                 i, j, $signed(mem_C_quantized[i*N + j]), $signed(mem_C_quantized_golden[i*N + j]));
                    end
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt <= M*N/1000 *5  &&  huge_error == 0) // 允許0.5%誤差
        begin
            $display("=========================================");
            $display("= Quantized results are correct! :)     =");
            $display("= Total Err: %0d out of %0d elements   =", err_cnt, M*N);
            $display("= Err rate : %0.4f %%                   =", (err_cnt *100.0)/(M*N));
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end
        else
        begin
            for (i = 0; i < M; i = i + 1)
            begin
                for (j = 0; j < N; j = j + 1)
                begin
                    if (mem_C_quantized[i*N + j] !== mem_C_quantized_golden[i*N + j])
                    begin
                        $display("Error at C_quantized[%0d][%0d]: DUT=%d, GOLDEN=%d",
                                 i, j, $signed(mem_C_quantized[i*N + j]), $signed(mem_C_quantized_golden[i*N + j]));
                    end
                end
            end
            $display(" Quantized results %0d errors found! :(", err_cnt);
            $display(" error rate : %0.4f %%", (err_cnt *100.0)/(M*N));
            $display(" Ecceeding allowable error rate of 0.5%%");
            $display(" Total Huge errors (>=2): %0d", huge_error);
            $display(" Max errors allowed: %0d", M*N/1000 *5);
            $display("=========================================");
        end
    end
endtask

task collect_softmax_result;
    integer n_count;
    integer m_count;
    begin
        if (!i_rst_n)
        begin
            n_count = 0;
            m_count = 0;
            softmax_done = 1'b0;
        end
        else
        begin
            if (o_softmax_valid)
            begin
                for (i = 0; i <VECTOR_LANES; i = i + 1)
                begin
                    mem_C_softmax[(m_count *VECTOR_LANES *N) + (n_count) + i *N] =
                                 o_softmax[16 *i +: 16];
                end

                // ----------------------------------------------------------
                // 輸出計數器更新
                // ----------------------------------------------------------
                n_count = n_count + 1;
                if (n_count == N)
                begin
                    n_count = 0;
                    m_count = m_count + 1;
                    if (m_count == M /VECTOR_LANES)
                    begin
                        m_count = 0;
                        softmax_done = 1'b1;
                        $display("C softmax Collection Complete!");
                        $display("=========================================");
                    end
                end
            end
        end
    end
endtask
task check_softmax_result;
    integer err_cnt;
    integer huge_error;
    integer non_zero_cnt;
    begin
        err_cnt = 0;
        huge_error = 0;
        non_zero_cnt = 0;
        $display("");
        $display("Softmax Result Check:");
        for (i = 0; i < M; i = i + 1)
        begin
            for (j = 0; j < N; j = j + 1)
            begin
                if (mem_C_softmax_golden[i*N + j] != 0)
                    non_zero_cnt = non_zero_cnt + 1;

                if (mem_C_softmax[i*N + j] !== mem_C_softmax_golden[i*N + j])
                begin

                    if (($signed(mem_C_softmax[i*N + j] - mem_C_softmax_golden[i*N + j]) >= 2) ||
                            ($signed(mem_C_softmax_golden[i*N + j] - mem_C_softmax[i*N + j]) >= 2))
                    begin
                        huge_error = huge_error + 1;
                        // $display("Huge Error at C_softmax[%0d][%0d]: DUT=%d, GOLDEN=%d",
                        //          i, j, mem_C_softmax[i*N + j], mem_C_softmax_golden[i*N + j]);
                    end
                    err_cnt = err_cnt + 1;
                end
            end
        end
        if (err_cnt <= non_zero_cnt/1000 *5) // 允許0.5%誤差
        begin
            $display("=========================================");
            $display("= Softmax results are correct! :)       =");
            $display("= Total Err: %0d out of %0d elements     =", err_cnt, non_zero_cnt);
            $display("= Err rate : %0.4f %%                   =", (err_cnt *100.0)/(non_zero_cnt));
            $display("= Non-zero golden elements: %0d        =", non_zero_cnt);
            $display("= huge errors (>=2): %0d                  =", huge_error);
            if (`MODE == 2'b00)
                $display("=         (INT4_VSQ Mode)               =");
            else if (`MODE == 2'b01)
                $display("=         (INT4 Mode)                   =");
            else if (`MODE == 2'b10)
                $display("=         (INT8 Mode)                   =");
            else
                $display("=         (Default Mode)                =");
            $display("=========================================");
        end
        else
        begin
            for (i = 0; i < M; i = i + 1)
            begin
                for (j = 0; j < N; j = j + 1)
                begin
                    if (mem_C_softmax[i*N + j] !== mem_C_softmax_golden[i*N + j])
                    begin
                        if (($signed(mem_C_softmax[i*N + j] - mem_C_softmax_golden[i*N + j]) >= 2) ||
                                ($signed(mem_C_softmax_golden[i*N + j] - mem_C_softmax[i*N + j]) >= 2))
                        begin
                            $display("Huge Error at C_softmax[%0d][%0d]: DUT=%d, GOLDEN=%d",
                                     i, j, mem_C_softmax[i*N + j], mem_C_softmax_golden[i*N + j]);
                        end
                        else
                        begin
                            $display("     Error at C_softmax[%0d][%0d]: DUT=%d, GOLDEN=%d",
                                     i, j, mem_C_softmax[i*N + j], mem_C_softmax_golden[i*N + j]);
                        end

                    end
                end
            end
            $display(" Softmax results %0d errors found! :(", err_cnt);
            $display(" error rate : %0.4f %%", (err_cnt *100.0)/(non_zero_cnt));
            $display(" Ecceeding allowable error rate of 0.5%%");
            $display(" Total Huge errors (>=2): %0d", huge_error);
            $display(" Max errors allowed: %0d", non_zero_cnt/1000 *5);
            $display(" Non-zero golden elements: %0d", non_zero_cnt);
            $display("=========================================");
        end
    end
endtask
task check_results;
    begin
        check_acc_result;
        check_scaled_result;
        check_biased_result;
        check_truncated_result;
        if (`MODE == 2'b00)
        begin
            check_vectormax_result;
            check_scale_factor_result;
        end
        check_quantized_result;
        check_softmax_result;
    end
endtask

//============================================================
// Debug Task
//============================================================
task display_readmemh;
    begin
        $display("=========================================");
        $display("Loaded Data Check:");
        $display("=========================================");
        $display("Matrix A (INT4): (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
            begin
                $write("%d ", mem_A[i*K + j]);
            end
            $write("\n");
        end
        $display("Matrix B (INT4):  (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
            begin
                $write("%d ", mem_B[i*N + j]);
            end
            $write("\n");
        end
        $display("Matrix A Scales: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
            begin
                $write("%d ", mem_A_scale[i*K /`VECTOR_SIZE + j]);
            end
            $write("\n");
        end
        $write("\n");
        $display("Matrix B Scales: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
            begin
                $write("%d ", mem_B_scale[i*N /VECTOR_SIZE_int4 + j]);
            end
            $write("\n");
        end
        $write("\n");
        $display("Matrix C_24bit Golden: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
                $write("%d ", mem_C_24bit_golden[i*N + j]);
            $write("\n");
        end
        $write("\n");
        $write("AB_scale Global: %d", mem_AB_scale[0]);
        $write("\n");
        $display("Matrix C_scaled Golden: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
                $write("%d ", mem_C_scaled_golden[i*N + j]);
            $write("\n");
        end
        $write("\n");
        $display("Biases: (前4個)");
        for (i = 0; i < 4; i = i + 1)
        begin
            $write("%d ", mem_bias[i]);
            $write("\n");
        end
        $write("\n");
        $display("Matrix C_biased Golden: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
                $write("%d ", mem_C_biased_golden[i*N + j]);
            $write("\n");
        end
        $write("\n");
        $display("Matrix C_truncated Golden: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
                $write("%d ", mem_C_truncated_golden[i*N + j]);
            $write("\n");
        end
        $write("\n");
        $display("Matrix C_vectormax Golden: (左上4x2子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 2; j = j + 1)
                $write("%d ", mem_C_vectormax_golden[i*N /`VECTOR_SIZE + j]);
            $write("\n");
        end
        $write("\n");
        $display("Matrix C_quantized Golden: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
                $write("%d ", mem_C_quantized_golden[i*N + j]);
            $write("\n");
        end
        $write("\n");
        $display("Matrix C_quantized_scale_factor Golden: (左上4x2子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 2; j = j + 1)
                $write("%d ", mem_C_quantized_scale_factor_golden[i*N /`VECTOR_SIZE + j]);
            $write("\n");
        end
        $write("\n");
        $display("Matrix C_softmax Golden: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
                $write("%d ", mem_C_softmax_golden[i*N + j]);
            $write("\n");
        end
        $write("\n");
    end
endtask
task display_input_data;
    begin
        $display("=========================================");
        $display("DUT Input Data Check:");
        $display("=========================================");
        $display("Input A (子矩陣):");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
            begin
                $write("%d ", $signed(i_A[`WIDTH *`VECTOR_SIZE *i + `WIDTH*j +: `WIDTH]));
            end
            $write("\n");
        end
        $write("\n");
        $display("Input B (4x1子向量):");
        for (i = 0; i < 4; i = i + 1)
        begin
            $write("%d ", $signed(i_B[`WIDTH *i +: `WIDTH]));
            $write("\n");
        end
        $write("\n");
        $display("Input A Scales (前4個):");
        for (i = 0; i < 4; i = i + 1)
        begin
            $write("%d ", i_A_scale[8*i +: 8]);
            $write("\n");
        end
        $write("\n");
        $display("Input B Scale:");
        $write("%d ", i_B_scale[7:0]);
        $write("\n");
    end
endtask
task display_acc_result;
    begin
        $display("=========================================");
        $display("ACC Result display:");
        $display("=========================================");
        $display("Matrix C DUT: (左上4x4子矩陣)");
        for (i = 0; i < 4; i = i + 1)
        begin
            for (j = 0; j < 4; j = j + 1)
            begin
                $write("%d ", mem_C_24bit[i*N + j]);
            end
            $write("\n");
        end
        $write("\n");
    end
endtask
endmodule
