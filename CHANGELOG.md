# Changelog

## 2026-12-15

- 更新 timing sign-off 結論：timeDesign -postRoute（OCV）setup WNS +0.076 ns、hold WNS +0.133 ns、0 violating paths，APR 無 violation。
- 說明 Report/timing_report.rpt 的 5 條負 slack 來自 write_sdf 前切換的 bcwc 分析設定，非 sign-off。
- 補上 antenna violation 與手動 jump layer 修正說明。

## Unreleased / curated baseline — 2026-09-16

- 建立可交接的 repository 結構與 Git 版本控制。
- 以 pain /home/b10504072/01_DL_ACC/ 的 test vector、flow script、reports、netlist 與 post-layout logs 作為目前可重現版本。
- 合併本機的 analysis、power/area 原始資料、週報、期末報告、PPTX、截圖與歷史資料。
- 加入 source provenance、artifact policy、reproducibility、development history 與 project status 文件。
- 由報告數字生成 power-density、area breakdown、clock/stage-cycle 圖表與 CSV。
- 將大檔 core_syn.v、core_apr.v 與 APR 輔助影片設為 Git LFS 對象。
- 明確記錄 APR detailed timing report 與 summary timing report 之間的 setup 結果差異，保留為待確認事項。

