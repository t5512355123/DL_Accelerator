import matplotlib.pyplot as plt
import re

# 1. 貼入你的 Area Report 內容
report_text = """
 
****************************************
Report : area
Design : core
Version: U-2022.12
Date   : Thu Feb 12 16:46:55 2026
****************************************

Library(s) Used:

    slow (File: /home/raid7_2/course/cvsd/CBDK_IC_Contest/CIC/SynopsysDC/db/slow.db)

Number of ports:                        47006
Number of nets:                        709464
Number of cells:                       641463
Number of combinational cells:         557997
Number of sequential cells:             83412
Number of macros/black boxes:               0
Number of buf/inv:                      75550
Number of references:                      17

Combinational area:            6526696.451722
Buf/Inv area:                   426320.678033
Noncombinational area:         2291080.963055
Macro/Black Box area:                0.000000
Net Interconnect area:        74844612.790039

Total cell area:               8817777.414777
Total area:                   83662390.204816

Hierarchical area distribution
------------------------------

                                  Global cell area                Local cell area
                                  ---------------------  ---------------------------------- 
Hierarchical cell                 Absolute      Percent  Combi-        Noncombi-     Black-
                                  Total         Total    national      national      boxes   Design
--------------------------------  ------------  -------  ------------  ------------  ------  ----------------------------------------------------
core                              8817777.4148    100.0     1809.4284     4245.1975  0.0000  core
u_acc                              342114.3646      3.9   166878.1843   175236.1802  0.0000  acc_K256_VS_int464_VL16_AD16
u_buffer                          2331526.5582     26.4     1804.3362        0.0000  0.0000  buffer_N128_VS_int464_VL16
u_buffer/u_quantize_buffer         777870.8878      8.8   360717.8565   417153.0312  0.0000  quantize_buffer_VS_int464_VL16
u_buffer/u_softmax_buffer         1551851.3342     17.6   717545.2717   834306.0625  0.0000  softmax_buffer_N128_VL16
u_mac                             3946556.8420     44.8  3379321.3969   567235.4451  0.0000  mac_VS_int464_VS_int832_VL16_WIDTH_int44_WIDTH_int88
u_ppu                              891651.0098     10.1     1035.4140    10428.8258  0.0000  ppu_VS_int464_VL16_AD16_GLOBAL_MAX64_LUT_SIZE512
u_ppu/u_bias                        48866.4484      0.6    32583.2899    16283.1585  0.0000  bias_VL16
u_ppu/u_quantize                   325651.2839      3.7   270395.8206    55255.4633  0.0000  quantize_VS_int464_GLOBAL_MAX64
u_ppu/u_reciprocal                  11489.7006      0.1     2182.8564       50.9220  0.0000  reciprocal_LUT_SIZE512
u_ppu/u_reciprocal/reciprocal_lut_inst
                                     9255.9222      0.1     9255.9222        0.0000  0.0000  reciprocal_lut
u_ppu/u_scale                      460345.0628      5.2   417086.8230    43258.2398  0.0000  scale_VL16_AD16
u_ppu/u_truncate                     4216.3418      0.0     4216.3418        0.0000  0.0000  truncate_VL16
u_ppu/u_vectormax                   29617.9325      0.3    19973.3057     9644.6269  0.0000  vectormax_VS_int464_VL16_AD16
u_softmax                         1299874.0143     14.7        0.0000        0.0000  0.0000  softmax_N128_VL16
u_softmax/softmax_core_inst       1289888.2100     14.6   891316.6194   151406.3852  0.0000  softmax_core_N128_VL16
u_softmax/softmax_core_inst/GEN_EXP2_LUT[0].softmax_exp2_lut_inst
                                     7816.5271      0.1     7816.5271        0.0000  0.0000  softmax_exp2_lut_31
u_softmax/softmax_core_inst/GEN_EXP2_LUT[10].softmax_exp2_lut_inst
                                     7801.2504      0.1     7801.2504        0.0000  0.0000  softmax_exp2_lut_21
u_softmax/softmax_core_inst/GEN_EXP2_LUT[11].softmax_exp2_lut_inst
                                     7740.1440      0.1     7740.1440        0.0000  0.0000  softmax_exp2_lut_20
u_softmax/softmax_core_inst/GEN_EXP2_LUT[12].softmax_exp2_lut_inst
                                     7728.2623      0.1     7728.2623        0.0000  0.0000  softmax_exp2_lut_19
u_softmax/softmax_core_inst/GEN_EXP2_LUT[13].softmax_exp2_lut_inst
                                     7874.2387      0.1     7874.2387        0.0000  0.0000  softmax_exp2_lut_18
u_softmax/softmax_core_inst/GEN_EXP2_LUT[14].softmax_exp2_lut_inst
                                     7753.7233      0.1     7753.7233        0.0000  0.0000  softmax_exp2_lut_17
u_softmax/softmax_core_inst/GEN_EXP2_LUT[15].softmax_exp2_lut_inst
                                     7718.0779      0.1     7718.0779        0.0000  0.0000  softmax_exp2_lut_16
u_softmax/softmax_core_inst/GEN_EXP2_LUT[1].softmax_exp2_lut_inst
                                     7896.3049      0.1     7896.3049        0.0000  0.0000  softmax_exp2_lut_30
u_softmax/softmax_core_inst/GEN_EXP2_LUT[2].softmax_exp2_lut_inst
                                     7719.7753      0.1     7719.7753        0.0000  0.0000  softmax_exp2_lut_29
u_softmax/softmax_core_inst/GEN_EXP2_LUT[3].softmax_exp2_lut_inst
                                     7623.0235      0.1     7623.0235        0.0000  0.0000  softmax_exp2_lut_28
u_softmax/softmax_core_inst/GEN_EXP2_LUT[4].softmax_exp2_lut_inst
                                     7660.3663      0.1     7660.3663        0.0000  0.0000  softmax_exp2_lut_27
u_softmax/softmax_core_inst/GEN_EXP2_LUT[5].softmax_exp2_lut_inst
                                     7665.4585      0.1     7665.4585        0.0000  0.0000  softmax_exp2_lut_26
u_softmax/softmax_core_inst/GEN_EXP2_LUT[6].softmax_exp2_lut_inst
                                     7617.9313      0.1     7617.9313        0.0000  0.0000  softmax_exp2_lut_25
u_softmax/softmax_core_inst/GEN_EXP2_LUT[7].softmax_exp2_lut_inst
                                     7723.1701      0.1     7723.1701        0.0000  0.0000  softmax_exp2_lut_24
u_softmax/softmax_core_inst/GEN_EXP2_LUT[8].softmax_exp2_lut_inst
                                     7741.8415      0.1     7741.8415        0.0000  0.0000  softmax_exp2_lut_23
u_softmax/softmax_core_inst/GEN_EXP2_LUT[9].softmax_exp2_lut_inst
                                     7707.8935      0.1     7707.8935        0.0000  0.0000  softmax_exp2_lut_22
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[0].softmax_exp2_lut_inst
                                     7706.1961      0.1     7315.7941      390.4020  0.0000  softmax_exp2_lut_15
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[10].softmax_exp2_lut_inst
                                     7616.2339      0.1     7264.8721      351.3618  0.0000  softmax_exp2_lut_5
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[11].softmax_exp2_lut_inst
                                     7699.4065      0.1     7351.4395      347.9670  0.0000  softmax_exp2_lut_4
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[12].softmax_exp2_lut_inst
                                     7677.3403      0.1     7324.2811      353.0592  0.0000  softmax_exp2_lut_3
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[13].softmax_exp2_lut_inst
                                     7714.6830      0.1     7314.0967      400.5864  0.0000  softmax_exp2_lut_2
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[14].softmax_exp2_lut_inst
                                     7690.9195      0.1     7315.7940      375.1254  0.0000  softmax_exp2_lut_1
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[15].softmax_exp2_lut_inst
                                     7770.6973      0.1     7342.9525      427.7448  0.0000  softmax_exp2_lut_0
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[1].softmax_exp2_lut_inst
                                     7723.1700      0.1     7322.5836      400.5864  0.0000  softmax_exp2_lut_14
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[2].softmax_exp2_lut_inst
                                     7748.6310      0.1     7348.0446      400.5864  0.0000  softmax_exp2_lut_13
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[3].softmax_exp2_lut_inst
                                     7719.7753      0.1     7303.9123      415.8630  0.0000  softmax_exp2_lut_12
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[4].softmax_exp2_lut_inst
                                     7755.4207      0.1     7348.0447      407.3760  0.0000  softmax_exp2_lut_11
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[5].softmax_exp2_lut_inst
                                     7712.9856      0.1     7297.1226      415.8630  0.0000  softmax_exp2_lut_10
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[6].softmax_exp2_lut_inst
                                     7651.8793      0.1     7300.5175      351.3618  0.0000  softmax_exp2_lut_9
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[7].softmax_exp2_lut_inst
                                     7768.9999      0.1     7341.2551      427.7448  0.0000  softmax_exp2_lut_8
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[8].softmax_exp2_lut_inst
                                     7662.0637      0.1     7319.1889      342.8748  0.0000  softmax_exp2_lut_7
u_softmax/softmax_core_inst/PHASE2_GEN_EXP2_LUT[9].softmax_exp2_lut_inst
                                     7758.8154      0.1     7337.8602      420.9552  0.0000  softmax_exp2_lut_6
u_softmax/softmax_reciprocal_inst    9985.8043      0.1     2024.9982       25.4610  0.0000  softmax_reciprocal_LUT_SIZE512
u_softmax/softmax_reciprocal_inst/softmax_reciprocal_lut_inst
                                     7935.3451      0.1     7612.8391      322.5060  0.0000  softmax_reciprocal_lut
--------------------------------  ------------  -------  ------------  ------------  ------  ----------------------------------------------------
Total                                                    6526696.4517  2291080.9631  0.0000

1

"""

def analyze_area(text):
    # 抓取總面積 (Total cell area) 作為基準
    total_match = re.search(r"Total cell area:\s+([\d.]+)", text)
    total_area = float(total_match.group(1)) if total_match else 8817777.4148

    # 定義我們要分類的五大核心模組
    # 邏輯：只抓取 core 下的一層子模組，或者是路徑開頭的第一個名字
    categories = ['u_acc', 'u_buffer', 'u_mac', 'u_ppu', 'u_softmax']

    results = {cat: 0.0 for cat in categories}
    
    # 使用正則表達式抓取所有層級的資料
    # 抓取行首名稱、Absolute Total 與 Design 名稱
    lines = re.findall(r"^(\S+)\s+([\d.]+)\s+[\d.]+\s+[\d.]+\s+[\d.]+\s+[\d.]+\s+(\S+)", text, re.MULTILINE)
    
    for name, area_val, design in lines:
        area_val = float(area_val)
        # 排除 core 自己，避免重複算兩次總量
        if name == 'core':
            continue
        
        # 判斷模組歸屬（檢查路徑第一層）
        # 例如 u_buffer/u_quantize_buffer 會被歸類到 u_buffer
        top_level_name = name.split('/')[0]
        
        if top_level_name in results:
            # 只有當它是該路徑的最頂層時才加總，避免重複加總子模組
            # Report 邏輯：子模組已經包含在父模組的 Absolute Total 裡了
            if '/' not in name:
                results[top_level_name] = area_val

    # 計算其餘邏輯 (Others)
    known_sum = sum(results.values())
    
    # 把剩餘的面積歸類為 Others，確保不會出現負值
    # results['Others'] = max(0, total_area - known_sum)
    
    return results, total_area

# 執行分析
data, grand_total = analyze_area(report_text)

# 2. 繪製圖表
fig, ax = plt.subplots(figsize=(10, 7))

labels = list(data.keys())
values = list(data.values())
# 排除數值極小的項目避免標籤重疊
plot_labels = [l if v > (grand_total * 0.01) else "" for l, v in zip(labels, values)]

def fmt(pct):
    absolute = pct * grand_total / 100.0
    return f"{pct:.1f}%\n({absolute:,.0f} um²)"

colors = plt.cm.get_cmap('Set3')(range(len(labels)))
explode = [0.05 if v == max(values) else 0 for v in values] # 突顯最大塊

ax.pie(values, labels=labels, autopct=fmt, startangle=140, 
       colors=colors, explode=explode, shadow=False, pctdistance=0.75)

ax.set_title(f"Area Distribution Analysis\nTotal Cell Area: {grand_total:,.0f} um²", 
             fontsize=14, fontweight='bold')

plt.tight_layout()
plt.show()

# 輸出文字清單供備份
print("-" * 30)
for k, v in data.items():
    print(f"{k:12}: {v:12,.2f} um² ({v/grand_total*100:5.1f}%)")