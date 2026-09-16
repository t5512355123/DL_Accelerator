# Architecture

## Top-level dataflow

~~~mermaid
flowchart LR
    A[Input A / scales] --> B[AB buffer]
    W[Input B / scales] --> B
    B --> M[MAC array]
    M --> C[ACC partial sums]
    C --> S[Per-matrix scale]
    S --> R[Bias + ReLU]
    R --> T[Truncate]
    T --> Q[Quantize]
    T --> X[Softmax]
    Q --> O[Row/output conversion]
    X --> O
~~~

實際 RTL 以 01_RTL/ 為準；上圖描述資料流，不代表所有模組都在同一個 cycle 完成。

## Module map

| Concept | Current RTL | Role |
|---|---|---|
| Top-level | 01_RTL/core.v | 將 buffer、MAC、ACC 與 PPU 連起來 |
| Input storage / schedule | buffer.v、softmax_buffer.v、quantize_buffer.v | 暫存輸入、intermediate 與 output |
| Compute | mac.v、acc.v | 平行乘加與 partial-sum accumulation |
| Scaling | scale.v | per-matrix / per-row scale |
| Bias and activation | bias.v、ppu.v | bias 加法與 ReLU |
| Truncation | truncate.v | 固定點寬度截斷 |
| Quantization | quantize.v、reciprocal.v、reciprocal_lut.v | scale、round 與 reciprocal 近似 |
| Softmax | softmax.v、softmax_core.v、softmax_exp2_lut.v、softmax_reciprocal*.v | row max、exp2、sum、reciprocal、normalization |
| Vector maximum | vectormax.v | 找出 softmax / quantize 所需的 row maximum |

## Three operating modes

- **INT8**：較寬輸入，post-layout log 中 MAC 需要 8,199 cycles。
- **INT4**：較窄輸入，post-layout log 中 MAC 需要 4,103 cycles。
- **INT4_VSQ**：INT4 加上 vector/scale 相關路徑，MAC 同樣為 4,103 cycles，但 softmax compare set 不同。

三種模式共用主要 PPU / softmax 結構，差異由 testbench vectors、資料寬度與模式控制決定。完整 mode script 與 vector 對應見 00_TESTBED/、04_POWER/ 與 06_POST/。

## Fixed-point notes

以下來自期末報告、週報與 RTL 命名的交叉整理；若與某次 run 的 local parameter 不同，應以該 run 的 log / source 為準。

- reciprocal：輸入 Q9.0，輸出 Q0.16；用 LUT 初始化並以 Newton iteration x_(n+1) = x_n (2 - a x_n) 修正。
- bias：報告中標為 Q3.5。
- intermediate scaled / biased / ReLU：報告中以 Q24.16 表示。
- truncate：輸出標為 Q7.9。
- softmax：輸出以 unsigned Q0.16 表示。
- quantize：使用 per-row min/max，scale = (max - min) / 255，並以近似 reciprocal 避免昂貴除法，最後做 round 與 8-bit 輸出。

## Control boundary

testbench 將 A、B、scale、bias 與 golden vectors 放入 buffer；counter 逐步驅動 MAC/ACC。當 ACC 完成 partial accumulation，PPU 依序完成 scale、bias/ReLU、truncate，之後分派 quantize 與 softmax 所需的 row-level operation。這是理解 post-layout cycle log 的關鍵：MAC cycles 最大，PPU 子階段則由固定的 pipeline/lookup latency 組成。

