import matplotlib.pyplot as plt
import re

# 1. 你的 Power Report 內容
report_text = """
****************************************
Report : Time Based Power
	-hierarchy
	-levels 3
	-verbose
Design : core
Version: U-2022.12
Date   : Tue Feb 24 00:12:14 2026
****************************************

Sampling Interval: 0.001 ns

Library(s) Used:

    slow (File: /home/raid7_2/course/cvsd/CBDK_IC_Contest/orig_lib/aci/sc-x/synopsys/slow.db)


Operating Conditions: slow   Library: slow
Wire Load Model Mode: top

<no wire load model is set>

Power-specific unit information :
    Voltage Units = 1 V
    Capacitance Units = 1 pf
    Time Units = 1 ns
    Dynamic Power Units = 1 W
    Leakage Power Units = 1 W



                                      Int      Switch   Leak     Total
Hierarchy                             Power    Power    Power    Power    %
----------------------------------------------------------------------------------
core                                     0.316 6.65e-02 6.61e-03    0.390 100.0
  u_ppu (ppu_VS_int464_VL16_AD16_GLOBAL_MAX64_LUT_SIZE512)
                                      2.26e-02 5.02e-03 6.80e-04 2.83e-02   7.3
    u_truncate (truncate_VL16)        6.51e-05 2.75e-05 3.58e-06 9.61e-05   0.0
    u_bias (bias_VL16)                2.35e-03 2.92e-04 3.47e-05 2.68e-03   0.7
    u_reciprocal (reciprocal_LUT_SIZE512)
                                      2.75e-05 1.87e-05 4.19e-06 5.04e-05   0.0
      reciprocal_lut_inst (reciprocal_lut)
                                      1.15e-05 9.75e-06 3.20e-06 2.44e-05   0.0
    u_vectormax (vectormax_VS_int464_VL16_AD16)
                                      1.21e-03 1.35e-04 1.93e-05 1.37e-03   0.4
    u_scale (scale_VL16_AD16)         9.31e-03 2.34e-03 3.54e-04 1.20e-02   3.1
    u_quantize (quantize_VS_int464_GLOBAL_MAX64)
                                      8.10e-03 1.70e-03 2.48e-04 1.00e-02   2.6
  u_buffer (buffer_N128_VS_int464_VL16)
                                         0.140 1.46e-02 2.08e-03    0.157  40.3
    u_quantize_buffer (quantize_buffer_VS_int464_VL16)
                                      4.74e-02 6.19e-03 6.82e-04 5.43e-02  13.9
    u_softmax_buffer (softmax_buffer_N128_VL16)
                                      9.29e-02 8.36e-03 1.40e-03    0.103  26.3
  u_mac (mac_VS_int464_VS_int832_VL16_WIDTH_int44_WIDTH_int88)
                                      9.48e-02 2.14e-02 2.78e-03    0.119  30.5
  u_acc (acc_K256_VS_int464_VL16_AD16)
                                      2.59e-02 5.11e-03 2.81e-04 3.13e-02   8.0
  u_softmax (softmax_N128_VL16)       2.54e-02 7.48e-03 7.57e-04 3.37e-02   8.6
    softmax_core_inst (softmax_core_N128_VL16)
                                      2.54e-02 7.45e-03 7.52e-04 3.36e-02   8.6
      GEN_EXP2_LUT_7__softmax_exp2_lut_inst (softmax_exp2_lut_24)
                                      3.70e-05 3.51e-05 2.50e-06 7.46e-05   0.0
      GEN_EXP2_LUT_9__softmax_exp2_lut_inst (softmax_exp2_lut_22)
                                      3.99e-05 3.60e-05 2.66e-06 7.86e-05   0.0
      PHASE2_GEN_EXP2_LUT_10__softmax_exp2_lut_inst (softmax_exp2_lut_5)
                                      6.67e-05 3.01e-05 2.86e-06 9.97e-05   0.0
      PHASE2_GEN_EXP2_LUT_1__softmax_exp2_lut_inst (softmax_exp2_lut_14)
                                      6.82e-05 3.10e-05 2.90e-06 1.02e-04   0.0
      GEN_EXP2_LUT_10__softmax_exp2_lut_inst (softmax_exp2_lut_21)
                                      4.09e-05 3.85e-05 2.69e-06 8.21e-05   0.0
      GEN_EXP2_LUT_0__softmax_exp2_lut_inst (softmax_exp2_lut_31)
                                      4.07e-05 3.81e-05 2.78e-06 8.15e-05   0.0
      PHASE2_GEN_EXP2_LUT_12__softmax_exp2_lut_inst (softmax_exp2_lut_3)
                                      6.53e-05 2.86e-05 2.73e-06 9.65e-05   0.0
      PHASE2_GEN_EXP2_LUT_3__softmax_exp2_lut_inst (softmax_exp2_lut_12)
                                      6.77e-05 3.08e-05 2.82e-06 1.01e-04   0.0
      GEN_EXP2_LUT_12__softmax_exp2_lut_inst (softmax_exp2_lut_19)
                                      4.00e-05 3.49e-05 2.77e-06 7.76e-05   0.0
      GEN_EXP2_LUT_2__softmax_exp2_lut_inst (softmax_exp2_lut_29)
                                      3.59e-05 3.30e-05 2.61e-06 7.15e-05   0.0
      PHASE2_GEN_EXP2_LUT_14__softmax_exp2_lut_inst (softmax_exp2_lut_1)
                                      6.81e-05 3.04e-05 2.90e-06 1.01e-04   0.0
      PHASE2_GEN_EXP2_LUT_5__softmax_exp2_lut_inst (softmax_exp2_lut_10)
                                      6.87e-05 3.15e-05 2.87e-06 1.03e-04   0.0
      GEN_EXP2_LUT_14__softmax_exp2_lut_inst (softmax_exp2_lut_17)
                                      3.98e-05 3.65e-05 2.66e-06 7.89e-05   0.0
      GEN_EXP2_LUT_4__softmax_exp2_lut_inst (softmax_exp2_lut_27)
                                      3.80e-05 3.48e-05 2.63e-06 7.54e-05   0.0
      PHASE2_GEN_EXP2_LUT_7__softmax_exp2_lut_inst (softmax_exp2_lut_8)
                                      6.96e-05 3.22e-05 2.83e-06 1.05e-04   0.0
      GEN_EXP2_LUT_6__softmax_exp2_lut_inst (softmax_exp2_lut_25)
                                      3.73e-05 3.48e-05 2.56e-06 7.47e-05   0.0
      PHASE2_GEN_EXP2_LUT_9__softmax_exp2_lut_inst (softmax_exp2_lut_6)
                                      6.73e-05 3.00e-05 2.83e-06 1.00e-04   0.0
      GEN_EXP2_LUT_8__softmax_exp2_lut_inst (softmax_exp2_lut_23)
                                      4.19e-05 3.81e-05 2.77e-06 8.28e-05   0.0
      PHASE2_GEN_EXP2_LUT_0__softmax_exp2_lut_inst (softmax_exp2_lut_15)
                                      6.69e-05 3.00e-05 2.82e-06 9.98e-05   0.0
      PHASE2_GEN_EXP2_LUT_11__softmax_exp2_lut_inst (softmax_exp2_lut_4)
                                      6.49e-05 2.82e-05 2.83e-06 9.60e-05   0.0
      PHASE2_GEN_EXP2_LUT_2__softmax_exp2_lut_inst (softmax_exp2_lut_13)
                                      7.17e-05 3.40e-05 2.76e-06 1.08e-04   0.0
      GEN_EXP2_LUT_11__softmax_exp2_lut_inst (softmax_exp2_lut_20)
                                      3.70e-05 3.29e-05 2.65e-06 7.25e-05   0.0
      GEN_EXP2_LUT_1__softmax_exp2_lut_inst (softmax_exp2_lut_30)
                                      3.92e-05 3.60e-05 2.72e-06 7.79e-05   0.0
      PHASE2_GEN_EXP2_LUT_13__softmax_exp2_lut_inst (softmax_exp2_lut_2)
                                      6.74e-05 3.00e-05 2.85e-06 1.00e-04   0.0
      PHASE2_GEN_EXP2_LUT_4__softmax_exp2_lut_inst (softmax_exp2_lut_11)
                                      6.69e-05 3.02e-05 2.77e-06 9.98e-05   0.0
      GEN_EXP2_LUT_13__softmax_exp2_lut_inst (softmax_exp2_lut_18)
                                      3.79e-05 3.61e-05 2.69e-06 7.67e-05   0.0
      GEN_EXP2_LUT_3__softmax_exp2_lut_inst (softmax_exp2_lut_28)
                                      3.65e-05 3.40e-05 2.57e-06 7.31e-05   0.0
      PHASE2_GEN_EXP2_LUT_15__softmax_exp2_lut_inst (softmax_exp2_lut_0)
                                      6.46e-05 2.78e-05 2.80e-06 9.52e-05   0.0
      PHASE2_GEN_EXP2_LUT_6__softmax_exp2_lut_inst (softmax_exp2_lut_9)
                                      6.59e-05 2.92e-05 2.75e-06 9.78e-05   0.0
      GEN_EXP2_LUT_15__softmax_exp2_lut_inst (softmax_exp2_lut_16)
                                      3.90e-05 3.52e-05 2.62e-06 7.69e-05   0.0
      GEN_EXP2_LUT_5__softmax_exp2_lut_inst (softmax_exp2_lut_26)
                                      3.84e-05 3.39e-05 2.72e-06 7.50e-05   0.0
      PHASE2_GEN_EXP2_LUT_8__softmax_exp2_lut_inst (softmax_exp2_lut_7)
                                      6.52e-05 2.91e-05 2.81e-06 9.71e-05   0.0
    softmax_reciprocal_inst (softmax_reciprocal_LUT_SIZE512)
                                      4.43e-05 6.27e-06 4.12e-06 5.46e-05   0.0
      softmax_reciprocal_lut_inst (softmax_reciprocal_lut)
                                      3.86e-05 3.97e-06 2.82e-06 4.54e-05   0.0


                                      Peak     Peak            Glitch   X-tran
Hierarchy                             Power    Time            Power    Power
--------------------------------------------------------------------------------
core                                    16.376 3689.062-3689.063
                                                                  0.000 6.11e-07
  u_ppu (ppu_VS_int464_VL16_AD16_GLOBAL_MAX64_LUT_SIZE512)
                                         1.392 13326.537-13326.538
                                                                  0.000    0.000
    u_truncate (truncate_VL16)        4.73e-03 2536.719-2536.720
                                                                  0.000    0.000
    u_bias (bias_VL16)                   0.279 17232.804-17232.805
                                                                  0.000    0.000
    u_reciprocal (reciprocal_LUT_SIZE512)
                                      5.97e-03 19418.606-19418.607
                                                                  0.000    0.000
      reciprocal_lut_inst (reciprocal_lut)
                                      5.73e-03 19418.606-19418.607
                                                                  0.000    0.000
    u_vectormax (vectormax_VS_int464_VL16_AD16)
                                         0.238 7245.318-7245.319
                                                                  0.000    0.000
    u_scale (scale_VL16_AD16)            0.485 18926.536-18926.537
                                                                  0.000    0.000
    u_quantize (quantize_VS_int464_GLOBAL_MAX64)
                                         0.917 14895.287-14895.288
                                                                  0.000    0.000
  u_buffer (buffer_N128_VS_int464_VL16)
                                         9.974  17.115-17.116     0.000 3.88e-07
    u_quantize_buffer (quantize_buffer_VS_int464_VL16)
                                         4.928  14.086-14.087     0.000    0.000
    u_softmax_buffer (softmax_buffer_N128_VL16)
                                         8.209 451.565-451.566    0.000 3.88e-07
  u_mac (mac_VS_int464_VS_int832_VL16_WIDTH_int44_WIDTH_int88)
                                         4.069 20685.851-20685.852
                                                                  0.000    0.000
  u_acc (acc_K256_VS_int464_VL16_AD16)
                                         1.641 26120.308-26120.309
                                                                  0.000    0.000
  u_softmax (softmax_N128_VL16)          1.704 19689.068-19689.069
                                                                  0.000 2.23e-07
    softmax_core_inst (softmax_core_N128_VL16)
                                         1.702 19689.068-19689.069
                                                                  0.000 2.23e-07
      GEN_EXP2_LUT_7__softmax_exp2_lut_inst (softmax_exp2_lut_24)
                                      5.95e-03 3663.520-3663.521
                                                                  0.000    0.000
      GEN_EXP2_LUT_9__softmax_exp2_lut_inst (softmax_exp2_lut_22)
                                      1.59e-02 8856.693-8856.694
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_10__softmax_exp2_lut_inst (softmax_exp2_lut_5)
                                      1.29e-02 6764.080-6764.081
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_1__softmax_exp2_lut_inst (softmax_exp2_lut_14)
                                      1.72e-02 10568.965-10568.966
                                                                  0.000    0.000
      GEN_EXP2_LUT_10__softmax_exp2_lut_inst (softmax_exp2_lut_21)
                                      2.93e-03 14894.938-14894.939
                                                                  0.000    0.000
      GEN_EXP2_LUT_0__softmax_exp2_lut_inst (softmax_exp2_lut_31)
                                      2.71e-03 895.016-895.017    0.000    0.000
      PHASE2_GEN_EXP2_LUT_12__softmax_exp2_lut_inst (softmax_exp2_lut_3)
                                      1.26e-02 19876.571-19876.572
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_3__softmax_exp2_lut_inst (softmax_exp2_lut_12)
                                      1.27e-02 16295.318-16295.319
                                                                  0.000    0.000
      GEN_EXP2_LUT_12__softmax_exp2_lut_inst (softmax_exp2_lut_19)
                                      2.42e-03 13300.603-13300.604
                                                                  0.000    0.000
      GEN_EXP2_LUT_2__softmax_exp2_lut_inst (softmax_exp2_lut_29)
                                      9.90e-03 16863.304-16863.305
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_14__softmax_exp2_lut_inst (softmax_exp2_lut_1)
                                      1.30e-02 19770.291-19770.292
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_5__softmax_exp2_lut_inst (softmax_exp2_lut_10)
                                      1.44e-02 22731.479-22731.480
                                                                  0.000    0.000
      GEN_EXP2_LUT_14__softmax_exp2_lut_inst (softmax_exp2_lut_17)
                                      1.85e-02 17250.031-17250.032
                                                                  0.000    0.000
      GEN_EXP2_LUT_4__softmax_exp2_lut_inst (softmax_exp2_lut_27)
                                      2.98e-03 12525.841-12525.842
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_7__softmax_exp2_lut_inst (softmax_exp2_lut_8)
                                      1.26e-02 16539.042-16539.043
                                                                  0.000    0.000
      GEN_EXP2_LUT_6__softmax_exp2_lut_inst (softmax_exp2_lut_25)
                                      3.54e-03 3669.699-3669.700
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_9__softmax_exp2_lut_inst (softmax_exp2_lut_6)
                                      1.25e-02 19489.070-19489.071
                                                                  0.000    0.000
      GEN_EXP2_LUT_8__softmax_exp2_lut_inst (softmax_exp2_lut_23)
                                      4.45e-03 16106.266-16106.267
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_0__softmax_exp2_lut_inst (softmax_exp2_lut_15)
                                      1.28e-02 10207.784-10207.785
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_11__softmax_exp2_lut_inst (softmax_exp2_lut_4)
                                      1.16e-02 16675.369-16675.370
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_2__softmax_exp2_lut_inst (softmax_exp2_lut_13)
                                      1.03e-02 19589.060-19589.061
                                                                  0.000    0.000
      GEN_EXP2_LUT_11__softmax_exp2_lut_inst (softmax_exp2_lut_20)
                                      2.12e-02 19668.517-19668.518
                                                                  0.000    0.000
      GEN_EXP2_LUT_1__softmax_exp2_lut_inst (softmax_exp2_lut_30)
                                      7.82e-03 9700.296-9700.297
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_13__softmax_exp2_lut_inst (softmax_exp2_lut_2)
                                      1.30e-02 26164.041-26164.042
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_4__softmax_exp2_lut_inst (softmax_exp2_lut_11)
                                      1.27e-02 26570.292-26570.293
                                                                  0.000    0.000
      GEN_EXP2_LUT_13__softmax_exp2_lut_inst (softmax_exp2_lut_18)
                                      3.21e-03 4069.082-4069.083
                                                                  0.000    0.000
      GEN_EXP2_LUT_3__softmax_exp2_lut_inst (softmax_exp2_lut_28)
                                      5.54e-03 3657.701-3657.702
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_15__softmax_exp2_lut_inst (softmax_exp2_lut_0)
                                      9.51e-03   4.599-4.600      0.000    0.000
      PHASE2_GEN_EXP2_LUT_6__softmax_exp2_lut_inst (softmax_exp2_lut_9)
                                      1.31e-02 25951.570-25951.571
                                                                  0.000    0.000
      GEN_EXP2_LUT_15__softmax_exp2_lut_inst (softmax_exp2_lut_16)
                                      1.47e-02 26062.594-26062.595
                                                                  0.000    0.000
      GEN_EXP2_LUT_5__softmax_exp2_lut_inst (softmax_exp2_lut_26)
                                      1.05e-02 24544.343-24544.344
                                                                  0.000    0.000
      PHASE2_GEN_EXP2_LUT_8__softmax_exp2_lut_inst (softmax_exp2_lut_7)
                                      1.26e-02 10107.784-10107.785
                                                                  0.000    0.000
    softmax_reciprocal_inst (softmax_reciprocal_LUT_SIZE512)
                                      1.10e-02 16201.542-16201.543
                                                                  0.000    0.000
      softmax_reciprocal_lut_inst (softmax_reciprocal_lut)
                                      1.04e-02 16201.542-16201.543
                                                                  0.000    0.000
1
****************************************
Report : Time Based Power
Design : core
Version: U-2022.12
Date   : Tue Feb 24 00:12:14 2026
****************************************



  Attributes
  ----------
      i  -  Including register clock pin internal power
      u  -  User defined power group

                        Internal  Switching  Leakage    Total
Power Group             Power     Power      Power      Power   (     %)  Attrs
--------------------------------------------------------------------------------
clock_network              0.0000    0.0000    0.0000    0.0000 ( 0.00%)  i
register                   0.0000    0.0000    0.0000    0.0000 ( 0.00%)  
combinational              0.0776    0.0644 5.043e-03    0.1470 (37.74%)  
sequential                 0.2389 2.128e-03 1.564e-03    0.2426 (62.26%)  
memory                     0.0000    0.0000    0.0000    0.0000 ( 0.00%)  
io_pad                     0.0000    0.0000    0.0000    0.0000 ( 0.00%)  
black_box                  0.0000    0.0000    0.0000    0.0000 ( 0.00%)  

  Net Switching Power  =    0.0665   (17.08%)
  Cell Internal Power  =    0.3164   (81.23%)
  Cell Leakage Power   = 6.607e-03   ( 1.70%)
                         ---------
Total Power            =    0.3896  (100.00%)

X Transition Power     = 6.112e-07
Glitching Power        =    0.0000

Peak Power             =   16.3760
Peak Time              =  3689.062

1

"""

def parse_power_report(text):
    # 抓取 core 總值作為分母 (0.390)
    core_match = re.search(r"core\s+[\d.e+-]+\s+[\d.e+-]+\s+[\d.e+-]+\s+([\d.e+-]+)", text)
    total_val = float(core_match.group(1)) if core_match else 0.390

    # 只抓取第一層子模組，避免重複計算 (例如避免抓到 u_ppu 內部的子項)
    # 我們精確匹配行首為空白後接模組名的行
    hierarchy_data = {}
    modules = {
        'u_ppu': 0.0283, 
        'u_buffer': 0.157, 
        'u_mac': 0.119, 
        'u_acc': 0.0313, 
        'u_softmax': 0.0337
    }
    
    for mod in modules.keys():
        # 匹配模組名稱及其對應的 Total Power (該行第四個數字)
        pattern = rf"^\s+{mod}\s+.*?\s+([\d.e+-]+)\s+\d+\.\d+$"
        match = re.search(pattern, text, re.MULTILINE)
        if match:
            hierarchy_data[mod] = float(match.group(1))
        else:
            # 如果 Regex 沒抓到，使用 Report 上的已知固定值
            hierarchy_data[mod] = modules[mod]

    # 計算 Others 並確保不為負
    known_sum = sum(hierarchy_data.values())
    others_val = total_val - known_sum
    hierarchy_data['Others'] = max(0, round(others_val, 4))
    
    # 功耗類型解析
    type_data = {
        'Internal': 0.3164,
        'Switching': 0.0665,
        'Leakage': 0.0066
    }
    # 嘗試從文字動態抓取
    try:
        type_data['Internal'] = float(re.search(r"Cell Internal Power\s+=\s+([\d.e+-]+)", text).group(1))
        type_data['Switching'] = float(re.search(r"Net Switching Power\s+=\s+([\d.e+-]+)", text).group(1))
        type_data['Leakage'] = float(re.search(r"Cell Leakage Power\s+=\s+([\d.e+-]+)", text).group(1))
    except:
        pass
        
    return hierarchy_data, type_data

# 執行解析
hierarchy, p_types = parse_power_report(report_text)

# 2. 繪圖
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(16, 8))

def make_autopct(values):
    def my_autopct(pct):
        total = sum(values)
        val = pct * total / 100.0
        return f'{pct:.1f}%\n({val:.3f}W)'
    return my_autopct

# 圖一：Hierarchy
ax1.pie(hierarchy.values(), labels=hierarchy.keys(), 
        autopct=make_autopct(hierarchy.values()), 
        startangle=140, colors=plt.cm.Pastel1.colors, shadow=False)
ax1.set_title("Module Power Breakdown (W / %)", fontsize=14, fontweight='bold')

# 圖二：Power Type
ax2.pie(p_types.values(), labels=p_types.keys(), 
        autopct=make_autopct(p_types.values()), 
        startangle=140, colors=['#ff9999','#66b3ff','#99ff99'], shadow=False)
ax2.set_title("Power Type Breakdown (W / %)", fontsize=14, fontweight='bold')

plt.tight_layout()
plt.show()