# gen_inv_lut_verilog.py
# 產生 Verilog 格式的 128 筆倒數 LUT (Q0.16)，對應輸入 Q8.0 範圍 1~511

NUM_ENTRIES = 256  # LUT 條目數
MAX_INPUT = 2**16-1  # 最大輸入值 65535
STEP = MAX_INPUT / NUM_ENTRIES  # 每區段寬度

print("// === Auto-generated reciprocal LUT (Q0.16) ===")
print("// Range: x in [1, 511], entries = 128\n")

for i in range(NUM_ENTRIES):
    # 取每個區段的中心點當代表值
    x_center = 1 + i * STEP + STEP / 2
    recip = 1.0 / x_center
    val = int(round(recip * (1 << 16)))  # 轉成 Q0.16

    # 飽和限制 (避免超過 16-bit)
    if val > 65535:
        val = 65535

    print(f"        inv_lut[{i:3}] = 16'd{val:5}; // 1/{x_center:7.3f} ≈ {recip:1.6f}")
