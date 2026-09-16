import numpy as np
M = 4
N = 4
i_2D = [[2,8,24,23],
        [255,255,255,249],
        [50,51,52,53],
        [100,101,102,103]]

print("Input Matrix (Q8.0):")
print(np.array(i_2D))
#----------------------------------
# softmax using 2 base
#----------------------------------
o_2D = []

for r in range(len(i_2D)):
    row = i_2D[r]

    # 1. 找最大值
    max_val = row[0]
    for i in range(1, len(row)):
        if row[i] > max_val:
            max_val = row[i]

    # 2. 計算 2^(x - max)
    exp2 = []
    for i in range(len(row)):
        diff = row[i] - max_val
        val = 2 ** diff  # base 2
        exp2.append(val)

    # 3. 求和
    s = 0.0
    for i in range(len(exp2)):
        s += exp2[i]

    # 4. 正規化並轉成 Q0.8
    sm_q8 = []
    for i in range(len(exp2)):
        if s == 0:
            p = 0.0
        else:
            p = exp2[i] / s
        q = int(round(p * 256))  # Q0.8 scaling
        if q > 255:
            q = 255
        sm_q8.append(q)

    o_2D.append(sm_q8)

# 5. 顯示結果
for r in range(len(o_2D)):
    print(f"a{r+1}:")
    for i in range(len(i_2D[r])):
        in_val = i_2D[r][i]
        in_bin = format(in_val, '08b')  # Q8.0 binary
        out_int = o_2D[r][i]
        out_float = out_int / 256
        out_bin = format(out_int, '08b')  # Q0.8 binary
        print(f"In: {in_val:>3} (Q8.0={in_bin})  →  Out: Q0.8={out_int:3d} ({out_float:6.4f})  bin={out_bin}")
    print()

#----------------------------------
# 產生 Verilog 測試矩陣
#----------------------------------

i_1D = []
for i in range(M):
    for j in range(N):
        i_1D.append(i_2D[M-1-i][N-1-j])
# print("i_1D:\n", np.array(i_1D))

verilog_str = "i_1D = {\n        "
verilog_str += ", ".join([f"8'd{x}" for x in i_1D])
verilog_str += "\n    };\nend"
print(verilog_str)

#----------------------------------
# verilog output matrix
#----------------------------------
o_1D = []
for i in range(M):
    for j in range(N):
        o_1D.append(o_2D[M-1-i][N-1-j])
# print("i_1D:\n", np.array(i_1D))

verilog_str = "o_1D = {\n        "
verilog_str += ", ".join([f"8'd{x}" for x in o_1D])
verilog_str += "\n    };\nend"
print(verilog_str)



"""
a1:
In:   2 (Q8.0=00000010)  →  Out: Q0.8=  0 (0.0000)  bin=00000000
In:   8 (Q8.0=00001000)  →  Out: Q0.8=  0 (0.0000)  bin=00000000
In:  24 (Q8.0=00011000)  →  Out: Q0.8=171 (0.6680)  bin=10101011
In:  23 (Q8.0=00010111)  →  Out: Q0.8= 85 (0.3320)  bin=01010101

a2:
In: 255 (Q8.0=11111111)  →  Out: Q0.8= 85 (0.3320)  bin=01010101
In: 255 (Q8.0=11111111)  →  Out: Q0.8= 85 (0.3320)  bin=01010101
In: 255 (Q8.0=11111111)  →  Out: Q0.8= 85 (0.3320)  bin=01010101
In: 249 (Q8.0=11111001)  →  Out: Q0.8=  1 (0.0039)  bin=00000001

a3:
In:  50 (Q8.0=00110010)  →  Out: Q0.8= 17 (0.0664)  bin=00010001
In:  51 (Q8.0=00110011)  →  Out: Q0.8= 34 (0.1328)  bin=00100010
In:  52 (Q8.0=00110100)  →  Out: Q0.8= 68 (0.2656)  bin=01000100
In:  53 (Q8.0=00110101)  →  Out: Q0.8=137 (0.5352)  bin=10001001

a4:
In: 100 (Q8.0=01100100)  →  Out: Q0.8= 17 (0.0664)  bin=00010001
In: 101 (Q8.0=01100101)  →  Out: Q0.8= 34 (0.1328)  bin=00100010
In: 102 (Q8.0=01100110)  →  Out: Q0.8= 68 (0.2656)  bin=01000100
In: 103 (Q8.0=01100111)  →  Out: Q0.8=137 (0.5352)  bin=10001001
"""