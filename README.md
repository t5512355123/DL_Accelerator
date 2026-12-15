# Deep Learning Accelerator

這是 01_Deep Learning Accelerator 的可交接、可追溯整理版。專案主軸是以硬體實作矩陣乘法與後處理資料路徑，支援 INT8、INT4 與 INT4_VSQ 三種模式，並串接 scaling、bias/ReLU、truncate、quantize 與 softmax。

本整理版的「目前版本」以 pain 上 /home/b10504072/01_DL_ACC/ 的執行檔、測試向量、報告與 post-layout log 為準；本機資料則補上分析表格、週報、期末報告、簡報、截圖與歷史版本。來源合併規則與差異說明見 docs/SOURCE_MAP.md。

## 目前完成度（2026-12-15 更新）

| 區段 | 目前結論 | 可查證證據 |
|---|---|---|
| RTL / 三種資料格式 | 已完成主要功能驗證 | 00_TESTBED/、01_RTL/、06_POST/run_06_*.log |
| Synthesis | 以 6.25 ns constraint 產生 netlist；報告顯示 slack 0.00 | 02_SYN/Report/ |
| Gate-level | 編譯錯誤 0；仍有 8,389 個 warning，主要與 SDF / $readmem 路徑有關 | 06_POST/run_06_*.log |
| APR / physical checks | DRC、connectivity、antenna 報告沒有違規 | 05_APR/core.geom.rpt、core.conn.rpt、core.antenna.rpt |
| APR timing sign-off | 通過：post-route setup WNS +0.076 ns、hold WNS +0.133 ns，TNS 0，violating paths 0；DRV 0 | 05_APR/timingReports/core_postRoute*.summary.gz |

因此目前的狀態是：**功能鏈路已完成；APR 在 6.25 ns（160 MHz）下 setup、hold、DRC、connectivity、antenna 都沒有 violation。**

註：Report/timing_report.rpt 是 12_run_after_fix_antenna_error.tcl 在 `setAnalysisMode -analysisType bcwc`（為了 write_sdf）之後才執行的 report_timing，分析設定和 sign-off 用的 timeDesign -postRoute（onChipVariation、CPPR both）不同，不作為 sign-off 依據。詳見 docs/PROJECT_STATUS.md。

Antenna：APR 過程中多次出現 process antenna violation，最後以手動 jump layer 修正（例如 i_A[573]：把一段長 METAL3 剪開，用 via 跳到 METAL5 再跳回 METAL3，讓蝕刻 METAL3 時 gate 只連到短線），修正後 core.antenna.rpt 為 0 violation；操作影片在 05_APR_support/。

三個 post-layout log 的 softmax 數值結果如下：INT4 為 7/4,289、0.1632%；INT4_VSQ 為 12/4,766、0.2518%；INT8 為 23 個錯誤、0.4681%。這些是 log 的原始數字，不把它們改寫成「零誤差」。

## 先看哪些文件

1. docs/PROJECT_STATUS.md：最新狀態、量測數字、未關閉項目。
2. docs/DEVELOPMENT_HISTORY.md：從演算法映射到 APR 的開發脈絡。
3. docs/EXPERIMENT_LOG.md：週報與每個 flow 的實驗紀錄。
4. docs/ARCHITECTURE.md：模組、fixed-point 格式與資料流。
5. docs/REPRODUCIBILITY.md：在 pain / EDA 環境重跑的順序與前置條件。
6. docs/SOURCE_MAP.md：本機、pain、歷史資料的來源與合併原則。

## 資料夾導覽

| 路徑 | 內容 |
|---|---|
| 00_TESTBED/ | 目前版本 testbench 與 INT8/INT4/INT4_VSQ 測試向量 |
| 01_RTL/ | RTL modules、file list 與 RTL simulation script |
| 02_SYN/ | Design Compiler script、6.25 ns constraint、netlist 與 synthesis reports |
| 03_GATE/ | Gate-level file list 與 simulation script |
| 04_POWER/ | PrimeTime power script、三種模式的 power log/report |
| 05_APR/ | Innovus script、floorplan/route summary、timing summary 與 physical checks |
| 05_APR_support/ | 本機整理的 APR 輔助 Tcl 與課程 Lab 文件 |
| 06_POST/ | post-layout 三種模式 simulation log |
| analysis/metrics/ | 從原始報告整理出的 CSV，供圖表與後續分析使用 |
| figures/ | 可直接放入報告的原始證據圖與整理圖 |
| docs/ | 交接文件、實驗紀錄、週報、期末報告、訓練資料與 artifact policy |
| presentations/ | PPTX 與簡報索引；Google Slides shortcut 僅保留在本機 |
| legacy/ | 本機 大四上 中可公開閱讀的歷史程式/報告摘錄，非目前執行版本 |
| 999_ANALYSIS/ | 原始分析程式、Excel 與 power report，保留原貌 |

## 重現流程

此 repository 不包含 PDK、標準元件庫與所有大型暫存資料，因此 Windows 一般環境不能直接完成 synthesis/APR。請在具備學校 EDA license 的 pain 環境執行，完整步驟見 docs/REPRODUCIBILITY.md。基本順序是：

~~~text
00_TESTBED -> 01_RTL -> 02_SYN -> 03_GATE -> 04_POWER -> 05_APR -> 06_POST
~~~

各階段的入口 script 依序為 01_RTL/run_01.sh、02_SYN/auto_syn.sh、03_GATE/run_03.sh、04_POWER/pt_script_mode.tcl、05_APR/10_run_all.tcl 與 06_POST/run_06.sh。實際執行前請先閱讀 script 內的 library、license 與絕對路徑設定。

## 量測圖

![Power versus density](figures/power_vs_density.png)

![Area breakdown](figures/area_breakdown.png)

![Clock and stage cycles](figures/clock_rate_stage_cycles.png)

原始數字與欄位定義在 analysis/metrics/README.md；圖表不補造缺失資料，也不把 synthesis area 與 APR area 當成同一種面積定義。

## 報告與簡報

- 期末報告：docs/final_report/final_report.pdf
- 週報索引：docs/weekly_reports/INDEX.md
- APR / verification training：docs/training/INDEX.md
- PPTX：presentations/plot.pptx

## 版本控制與資料政策

此整理版使用 main，大於一般 GitHub 單檔限制但仍具研究價值的 netlist 與教學影片透過 Git LFS 管理。PDK/library、SDF、APR database、波形資料、封存 tar/zip 與參考論文不推到公開 remote；它們的原始位置、大小與保留方式記在 docs/ARTIFACT_POLICY.md 與 source_inventory/。原始資料夾完全保留，不以本 repository 取代。

本專案目前沒有指定開源 license；課程程式、第三方 PDK 與研究參考資料請依原授權使用。

