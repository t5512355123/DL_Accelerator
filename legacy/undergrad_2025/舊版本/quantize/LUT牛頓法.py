NUM_ENTRIES = 128
MAX_INPUT = 2**16 - 1
STEP = MAX_INPUT / NUM_ENTRIES  # 每區段寬度

# ==========================
# 你可以改這裡 → 設定 Q0.N 精度
Q_PRECISION = 24    # 例如改成 18、20、24...
# ==========================

output_file = f"inv_lut_Q0_{Q_PRECISION}.txt"

with open(output_file, "w") as f:

    f.write(f"// === Auto-generated reciprocal LUT (Q0.{Q_PRECISION}) ===\n")
    f.write(f"// Entries = {NUM_ENTRIES}\n\n")

    for i in range(NUM_ENTRIES):
        # 每個區段中心
        x_center = 1 + i * STEP + STEP / 2
        recip = 1.0 / x_center

        # 轉成 Q0.N
        val = int(round(recip * (1 << Q_PRECISION)))

        # 飽和到對應 bit 寬
        max_val = (1 << Q_PRECISION) - 1
        if val > max_val:
            val = max_val

        # 印到檔案
        line = (
            f"inv_lut[{i:5}] = {Q_PRECISION}'d{val:>8}; "
            f"// 1/{x_center:10.6f} ≈ {recip:1.6f}\n"
        )
        f.write(line)

        # 同時印到 console（方便 debug）
        print(
            f"inv_lut[{i:3}] = {Q_PRECISION}'d{val:>8}; "
            f"// 1/{x_center:7.3f} ≈ {recip:1.6f}"
        )

print(f"\n已輸出到 {output_file}")
