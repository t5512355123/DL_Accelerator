# Project Status

更新日期：2026-09-16  
目前版本來源：pain /home/b10504072/01_DL_ACC/ 的最新檔案與 log；本機資料用於補充分析、歷史與報告。

## 一句話結論

DL Accelerator 的 RTL、三種量化模式與 post-layout 功能鏈路已有可查證結果；APR 的 DRC、connectivity、antenna 與 post-route summary 已通過，但詳細 setup timing report 仍有 5 條負 slack path，必須重新以同一 analysis view 做 sign-off。

## 完成度矩陣

| 階段 | 結果 | 證據 | 判定 |
|---|---|---|---|
| Testbench / vectors | 目前版本三組 INT8、INT4、INT4_VSQ vectors 已整理 | 00_TESTBED/test_vectors*、00_TESTBED/testbed.v | 完成 |
| RTL | MAC、ACC、scale、bias/ReLU、truncate、quantize、softmax 與控制模組均在目前 RTL | 01_RTL/ | 完成主要功能 |
| Synthesis | constraint 使用 6.25 ns；timing report 顯示 slack (MET) 0.00 | 02_SYN/core_dc.sdc、02_SYN/Report/core_syn.timing | 已產生；需保留 warning |
| Gate-level | 三組 log 顯示 compile error 0；每組仍有 8,389 warnings | 06_POST/run_06_*.log | 可跑，但 warning 未清理 |
| APR physical | DRC、connectivity、antenna 報告沒有發現違規 | 05_APR/core.geom.rpt、core.conn.rpt、core.antenna.rpt | 通過 |
| APR timing summary | post-route setup/hold summary 均為 0 violating paths | 05_APR/timingReports/core_postRoute*.summary.gz | summary 通過 |
| APR detailed timing | 5 條 setup path slack 為 -0.181、-0.172、-0.168、-0.160、-0.150 ns | 05_APR/Report/timing_report.rpt | 待關閉 |
| Power sweep | density 1.0 到 0.0 的 INT4/INT4_VSQ/INT8 數據已整理 | 999_ANALYSIS/plot.py、analysis/metrics/power_vs_density.csv | 完成資料整理 |

## Post-layout functional numbers

| Mode | Clock | MAC cycles | Simulation time | Softmax errors | Non-zero reference | Error rate | Large errors (>=2) |
|---|---:|---:|---:|---:|---:|---:|---:|
| INT4 | 6.25 ns / 160 MHz | 4,103 | 26,739,063 ps | 7 | 4,289 | 0.1632% | 4 |
| INT4_VSQ | 6.25 ns / 160 MHz | 4,103 | 26,739,063 ps | 12 | 4,766 | 0.2518% | 9 |
| INT8 | 6.25 ns / 160 MHz | 8,199 | 52,339,063 ps | 23 | 未在 log 中確認 | 0.4681% | 12 |

INT8 log 的錯誤率分母未在整理過程中另行推算，因此 CSV 以 log 的錯誤數與錯誤率為主，避免把未確認的分母寫成事實。原始 log 另有一行把 0.4681% 描述成超過 0.5%；數值本身小於 0.5%，這個文字矛盾需在下一次 testbench run 修正。

每個模式的 stage-cycle 詳細表見 analysis/metrics/stage_cycles.csv。

## Area evidence

- Synthesis：total cell area 8,817,777.414777 um^2；另有 total area 83,662,390.204816 um^2。兩者來自 synthesis report 的不同欄位，不應與 APR core area 直接混比。
- APR：analyzeFP.rpt 顯示 core area 11,023,553.822400 um^2、die/chip area 12,114,395.853600 um^2，core density 100%（physical-only summary 另顯示 standard-cell density 69.783%）。
- APR instance count：1,374,824 standard cells、macros 0、IO pins 12,858。
- Synthesis hierarchy 的主要模組占比與 APR hierarchy 面積已分開保存於 analysis/metrics/area_breakdown.csv；圖表標註來源定義。

## 目前未關閉項目

1. **P0 — timing sign-off**：釐清 core_postRoute.summary.gz 的正 slack/0 violating paths 與 Report/timing_report.rpt 的 5 條負 slack setup paths 是否使用相同的 mode、corner、analysis view 與報告時間點；重新輸出一份唯一的 setup_final.rpt。
2. **P1 — gate/post warnings**：確認 SDF annotation、空的 $readmem filename 與 testbench path；重新跑一份 warning 可解釋、vector 路徑明確的 log。
3. **P1 — synthesis warnings**：檢查 check_design.txt 中的 high-fanout 與 truncate_VL16 / LUT 連接警告，判斷哪些是刻意 tie-off、哪些是未接線。
4. **P2 — provenance**：補回缺少的 w05、w06、w08 週報，或在研究紀錄中提供缺失原因與替代證據。

## 建議的下一個可驗收成果

以目前 Git commit 為基準，在 pain 重新執行 APR timing analysis，保存 command、analysis view、corner、WNS/TNS/violating paths 與 timestamp；接著針對同一份 netlist 重跑三組 post-layout testbench，將 warning 分類並更新本頁與 EXPERIMENT_LOG.md。

