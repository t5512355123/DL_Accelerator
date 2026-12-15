# Development History

本頁把零散週報整理成「為什麼做、改了什麼、如何驗證、留下什麼證據」的開發脈絡。週報 PDF 是原始紀錄；本頁是為後來加入的人提供的導讀，不取代原始檔。

## Phase 1 — 演算法與矩陣映射

最早先用 Python 建立 sliding matrix multiplication model，確認矩陣維度、滑動方式與硬體資料排列。w03 使用 M=12, K=8, N=6 的小型設定，並以 VS=2, VL=4, AD=3 對照 Verilog 模擬；之後才擴大到 w07 的 M=64, K=128, N=64、VS=32, VL=16, AD=16 設定。

這個階段的價值是先固定 golden model 與資料介面，再開始做平行 MAC，避免把 mapping 錯誤誤認成 RTL 算術錯誤。相關歷史程式保存在 legacy/undergrad_2025/，目前可執行 flow 則在 00_TESTBED/ 與 01_RTL/。

## Phase 2 — MAC、buffer 與累加資料路徑

w04 完成 INT4_VSQ rounding/saturation/buffer、64-wide array，也同時建立 INT8 的 buffer / 32-wide array 版本。w07 再把 MAC、ACC 與 PPU 串起來，並加入 per-matrix scaling、bias 與 ReLU。

控制概念是由 testbench 驅動 AB buffer，counter 控制 buffer → MAC → ACC；當 partial accumulation 完成後，ACC 觸發 PPU。這個控制節點後來成為 softmax、quantize 與 row conversion 的共同資料邊界。

## Phase 3 — PPU、softmax 與 reciprocal

w09 先驗證小型 approximate softmax：row max、shift、sum、divide。w10 把 Vector max 與 Reciprocal 補入 PPU；w11 將 reciprocal 由較小 LUT 改為高精度 LUT / Newton iteration 的折衷設計，輸入採 Q9.0、輸出採 Q0.16，並觀察到輸入大於約 36 時近似品質較穩定。

之後 softmax 採 online normalization：先維護 row maximum，再對資料做 shift 與 exp2 LUT，最後用 reciprocal 完成 normalization。除硬體模組外，原始驗證向量也保留在 00_TESTBED/test_vectors*。

## Phase 4 — Quantize 與 pipeline 化

w12 完成 Quantize，將 division 改成 LUT + Newton iteration。w13 調整 Softmax 與 Quantize_golden 的連接，避免直接使用量化結果造成誤差放大，並重新驗證 INT8、INT4、INT4_VSQ。

w14 將 Softmax 與 Quantization 轉成 pipeline mode，接著進入 synthesis、gate-level 與 power analysis。這段演進也解釋了為什麼 repository 同時保留 golden、intermediate vector 與 post-layout log：每個中間節點都能定位 fixed-point 或控制時序的誤差。

## Phase 5 — Synthesis、APR 與 post-layout

目前 pain 版本的 synthesis constraint 是 6.25 ns（160 MHz），並產生 core_syn.v 與 synthesis reports。APR 先完成 floorplan、placement、CTS、route 與 antenna fix；core.geom.rpt、core.conn.rpt、core.antenna.rpt 都沒有列出違規。

post-layout testbench 已留下三種模式的 log，證明 ACC、scale、bias、ReLU、truncate 與 quantize 節點可比對；softmax 則呈現小於 0.5% 的 log error rate，但不是零誤差。APR timing sign-off 以 timeDesign -postRoute 的 setup/hold summary 為準，兩者都是 0 violating path；Report/timing_report.rpt 的負 slack 來自 write_sdf 前切換的 bcwc 分析設定，不是 sign-off 結果。Antenna violation 曾多次出現，最後以手動 jump layer（METAL3 → METAL5 → METAL3）修正。

## 版本與來源演進

原本本機資料夾沒有 .git，且 大四上 下面混有多個重複版本、PDK/library、暫存 database、封存檔與報告。pain 上的 01_DL_ACC 具有較新的 vectors、6.25 ns constraint、APR report 與 post-layout log。整理版以 pain execution tree 為目前主線，把本機報告與分析放到明確的 docs/、analysis/、figures/、presentations/ 與 legacy/，並將不可公開/不可重建的 artifact 列在 ARTIFACT_POLICY.md。

