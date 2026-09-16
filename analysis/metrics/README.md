# Metrics and Figures

這些 CSV 是從目前 repository 內的原始報告、power analysis 與 post-layout logs 整理出的可讀資料。Windows 可執行 scripts/generate_figures.ps1 重新生成 CSV 與 PNG；若環境已有 matplotlib，也可用 scripts/generate_figures.py。生成腳本中的常數都對應到 docs/PROJECT_STATUS.md 與 docs/EXPERIMENT_LOG.md 的證據。

| File | Meaning |
|---|---|
| power_vs_density.csv | density 1.0 → 0.0 的 INT4 / INT4_VSQ / INT8 power data |
| power_breakdown.csv | 0.3896 W 報告中的 internal / switching / leakage 組成 |
| area_breakdown.csv | synthesis hierarchy area 與 APR hierarchy；source 與定義分開記錄 |
| functional_results.csv | 三種 post-layout mode 的 softmax numeric results |
| stage_cycles.csv | clock、頻率與各 pipeline stage 的 cycle / ns |

## Definitions

- density 是原始 999_ANALYSIS/plot.py / power.xlsx 的欄位；sparsity = 1 - density。
- power 數字保留原始表格的數值與單位標記 W；不替報告猜測 G/W/M 的轉換。
- synthesis 與 APR area 來自不同工具/報告定義，應分圖呈現。
- INT8 post-layout log 的錯誤率有數值與文字訊息不一致，CSV 保留 numeric value 並在 notes 欄註明。

## Figures

- figures/power_vs_density.png
- figures/power_breakdown.png
- figures/area_breakdown.png
- figures/clock_rate_stage_cycles.png
- figures/functional_error_rates.png

所有 PNG 都是由目前 CSV 對應的固定數字生成；若要更新，先更新證據來源與實驗紀錄，再重跑 generator。

