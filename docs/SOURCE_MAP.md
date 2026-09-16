# Source Map and Merge Rules

## Source roots

| Source | Purpose | Treatment |
|---|---|---|
| C:\Users\zenbook\我的雲端硬碟\碩士班研究資料\01_Deep Learning Accelerator | 本機研究資料、分析、週報、期末報告與歷史版本 | 保留原地；以可讀素材補入本 repository |
| /home/b10504072/01_DL_ACC/ on pain | 較新的 execution tree、vectors、6.25 ns constraint、APR reports 與 post-layout logs | 作為目前 flow 的 canonical source |
| 01_Deep Learning Accelerator_git | 整理後工作樹 | Git main、文件與可分享 artifact 的唯一整理入口 |

## Merge decisions

| Repository path | Chosen source | Reason |
|---|---|---|
| 00_TESTBED/ | pain | vectors 與目前 post-layout logs 配對 |
| 01_RTL/ | pain | current naming / flow script；RTL 主程式與本機版本比對一致 |
| 02_SYN/ | pain | 使用 6.25 ns constraint 與最新 synthesis reports |
| 03_GATE/ | pain | 與目前 gate/post flow 配對 |
| 04_POWER/ | pain | mode script 與三組 power report 配對 |
| 05_APR/ | pain | current Innovus scripts、physical checks、timing summaries 與 netlist |
| 06_POST/ | pain | current INT4 / INT4_VSQ / INT8 post-layout logs |
| 999_ANALYSIS/ | 本機 | 原始 power/area/softmax analysis、Excel 與 PPTX |
| docs/weekly_reports/ | 本機 | 週報 PDF；目前可找到 w03、w04、w07、w09–w15 |
| docs/final_report/ | 本機 | 期末報告、DOCX 與原始 README |
| figures/source/ | 本機 | APR、RTL、gate、post-layout 截圖 |
| legacy/undergrad_2025/ | 本機 | 過程中的可讀程式/報告摘錄，明確標成歷史版本 |
| 05_APR_support/ | 本機 | 輔助 Tcl、Lab5/6/7 與 antenna fix 教材/影片 |

## Important differences recorded

- pain 02_SYN/core_dc.sdc 使用 6.25 ns；本機舊版本曾出現 6.75 ns，因此不混用。
- pain testbench 的 FSDB dump 設定與本機舊版不同；目前以 pain 的 testbench 作為 post flow 對應版本。
- pain vectors 與本機 vectors 不同；目前版本的 vectors 以 pain 為準，本機版本仍在原始資料夾中保存。
- 01_RTL 主程式 hash 比對一致，但執行 script、vectors、reports 與不同 flow 階段不一定一致。

## Provenance manifests

- source_inventory/local_tree.tsv：本機原始資料夾的檔名、大小與修改時間。
- source_inventory/pain_tree.tsv：pain 原始資料夾的檔名、大小與修改時間。
- source_inventory/excluded_artifacts.md：未納入 remote 的大型、私有或不可公開 artifact。

