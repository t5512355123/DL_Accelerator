# gen_inv_lut_verilog.py
# 產生 Verilog 格式的 128 筆倒數 LUT (Q0.16)，對應輸入 Q16.0 範圍 1~2**16-1

NUM_ENTRIES = 512
MAX_INPUT = 2**16 - 1
STEP = MAX_INPUT / NUM_ENTRIES  # 每區段寬度

output_file = "inv_lut.txt"

with open(output_file, "w") as f:

    f.write("// === Auto-generated reciprocal LUT (Q0.16) ===\n")

    for i in range(NUM_ENTRIES):
        # 取每個區段的中心點
        x_center = 1 + i * STEP + STEP / 2
        recip = 1.0 / x_center
        val = int(round(recip * (1 << 16)))  # 轉成 Q0.16

        # 飽和避免超過 16bit
        if val > 65535:
            val = 65535

        line = f"inv_lut[{i:5}] = 16'd{val:5}; // 1/{x_center:10.6f} ≈ {recip:1.6f}\n"
        f.write(line)
        print(f"        inv_lut[{i:3}] = 16'd{val:5}; // 1/{x_center:7.3f} ≈ {recip:1.6f}")
print(f"已輸出到 {output_file}")
