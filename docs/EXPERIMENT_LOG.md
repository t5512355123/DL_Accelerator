# Experiment Log

本紀錄把週報、原始報告與 pain 執行 log 串成一條時間線。日期若只知道週次，就保留週次；報告明確提供的 timestamp 才寫入精確日期。原始檔仍在 docs/weekly_reports/、02_SYN/、05_APR/ 與 06_POST/。

## Chronological log

| 時間 | 實驗 / 變更 | 結果與解讀 | 證據 |
|---|---|---|---|
| w03 | 建立 Python sliding matrix multiplication 與小型 Verilog mapper；M=12,K=8,N=6 | Python 與 Vivado 結果對齊，先固定 mapping | weekly_reports/w03_progress_report.pdf |
| w04 | INT4_VSQ rounding/saturation/buffer、64-wide array；另做 INT8 buffer / 32-wide array | depth=1 buffer 與 Python sliding matrix simulation 已驗證 | weekly_reports/w04_progress_report.pdf |
| w07 | MAC、ACC、PPU；M=64,K=128,N=64 | 加入 per-matrix scale、bias、ReLU，為完整 data path 鋪路 | weekly_reports/w07_progress_report.pdf |
| w09 | approximate softmax | 驗證 row max、shift、sum、divide 的小型版本 | weekly_reports/w09_progress_report.pdf |
| w10 | 完成 PPU softmax | Vector max 與 Reciprocal 納入 pipeline | weekly_reports/w10_progress_report.pdf |
| w11 | reciprocal 精度改善 | Q9.0 → Q0.16；比較 512-word LUT 與 32-word LUT + 2 次 Newton iteration | weekly_reports/w11_progress_report.pdf |
| w12 | 完成 Quantize | Softmax/Quantize 的 division 改為 LUT + Newton | weekly_reports/w12_progress_report.pdf |
| w13 | 調整 Softmax 與 Quantize golden 的連接 | 降低誤差放大；INT8、INT4、INT4_VSQ 再驗證 | weekly_reports/w13_progress_report.pdf |
| w14 | Softmax / Quantization pipeline mode | 進入 synthesis、gate-level 與 power analysis | weekly_reports/w14_progress_report.pdf |
| w15 | APR | 週報宣稱的 physical checks 與面積整理在 final evidence；目前 pain 報告已補齊細節 | weekly_reports/w15_progress_report.pdf、05_APR/ |
| 2026-02-12 | pain synthesis report | 47006 ports、709464 nets、641463 cells；total cell area 8,817,777.414777 um^2 | 02_SYN/Report/core_syn.area |
| 2026-02-22 | pain APR / physical checks | routed；standard-cell/core area 11,023,553.8224 um^2、chip 12,114,395.8536 um^2；DRC/connectivity/antenna reports clean | 05_APR/analyzeFP.rpt、summaryReport.rpt、core.*.rpt |
| 2026-02-22 | post-route timing summaries | setup/hold summary 顯示 WNS 正值、TNS 0、violating paths 0 | 05_APR/timingReports/core_postRoute*.summary.gz |
| 2026-02-22 | report_timing（bcwc，write_sdf 之後） | 5 條 path -0.181 到 -0.150 ns；非 sign-off 設定，sign-off 以上一列 OCV summary 為準（2026-12-15 註記） | 05_APR/Report/timing_report.rpt |
| 2026-02-24 | power analysis | core total power report 0.3896 W（internal 0.3164 W、switching 0.0665 W、leakage 0.0066 W） | 999_ANALYSIS/Power_analysis.py、999_ANALYSIS/power_report/ |
| 2026-09-16 | repository curation | 合併兩來源；以 pain current flow 為主，補入本機分析/報告/簡報/截圖，產生 CSV/圖表與 provenance | docs/SOURCE_MAP.md、source_inventory/ |

## Post-layout result detail

| Mode | Clock / frequency | MAC | Scale | Bias | Truncate | Quantize | Softmax | Total simulation time |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| INT4 | 6.25 ns / 160 MHz | 4,103 cycles / 25,645 ns | 1 / 7 ns | 2 / 13 ns | 3 / 19 ns | 87 / 544 ns | 152 / 950 ns | 26,739,063 ps |
| INT4_VSQ | 6.25 ns / 160 MHz | 4,103 / 25,645 ns | 1 / 7 ns | 2 / 13 ns | 3 / 19 ns | 87 / 544 ns | 152 / 950 ns | 26,739,063 ps |
| INT8 | 6.25 ns / 160 MHz | 8,199 / 51,245 ns | 1 / 7 ns | 2 / 13 ns | 3 / 19 ns | 87 / 544 ns | 152 / 950 ns | 52,339,063 ps |

## Interpretation rules

- 0 errors in compilation means the simulator compiled; it does not mean every functional comparator passed.
- 06_POST logs show 0 compile errors but 8,389 warnings per mode, including missing/empty readmem paths and SDF-related messages.
- Softmax is approximate. Record the numeric error rate and large-error count; retain the log wording even when it contradicts the numeric threshold.
- The APR timing summary and detailed report disagree. Until a same-view rerun exists, the project is not marked timing-signed-off.

## Missing source records

目前找到 w03、w04、w07、w09、w10、w11、w12、w13、w14、w15；w05、w06、w08 原始週報未在本機來源中找到，沒有用其他文件冒充補齊。

