# =========================================
# 產生 Q8.0 -> Q0.16 倒數 LUT 的 Python 程式
# =========================================

def generate_inv_lut_q16(max_val=511):
    """
    產生 Q8.0 輸入的倒數 LUT，輸出為 Q0.16 整數
    LUT[x] = round(65536 / x)
    """
    lut = []
    for x in range(max_val + 1):
        if x == 0:
            lut.append(0)  # 避免除以0
        else:
            val = round((1 << 16) / x)  # 65536 / x
            if val > 0xFFFF:
                val = 0xFFFF  # 限制在16-bit
            lut.append(val)
    return lut



def print_verilog_initial(lut):
    print("reg [15:0] inv_lut [0:{}];".format(len(lut)-1))
    print("initial begin")
    for i, val in enumerate(lut):
        print("    inv_lut[{:3}] = 16'd{};".format(i, val))
    print("end")


if __name__ == "__main__":
    lut = generate_inv_lut_q16(511)
    print_verilog_initial(lut)
