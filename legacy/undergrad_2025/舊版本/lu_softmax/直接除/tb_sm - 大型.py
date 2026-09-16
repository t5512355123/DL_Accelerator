import numpy as np

M, K, N = 64,128,64
VS, VL, AD = 32, 16, 16
mode = "INT8"  # INT8 or FP32

# M, K, N = 12,8,6
# VS, VL, AD = 2, 4, 3
def saturating_add_24bit(a: int, b: int) -> int:
    """
    將兩個整數 (22-bit 與 24-bit) 相加，並做 24-bit 飽和運算。
    支援有號整數 (two's complement) 範圍。
    """

    # 24-bit 有號整數範圍
    min_val = -(1 << 23)      # -2^23 = -8,388,608
    max_val = (1 << 23) - 1   #  2^23 - 1 = 8,388,607

    result = a + b

    # 飽和處理
    if result > max_val:
        return max_val
    elif result < min_val:
        return min_val
    else:
        return result
def vsq_round_to_8bit(scale_a: int, scale_b: int) -> int:
    """
    模擬 VSQ 中 8-bit × 8-bit = 16-bit 再 round 成 8-bit 的過程。
    假設使用 Q8.8 固定小數格式 (右移 8 bits + 四捨五入)。
    """
    if not (0 <= scale_a <= 255 and 0 <= scale_b <= 255):
        raise ValueError("Inputs must be 8-bit integers (0~255).")

    product = scale_a * scale_b      # 16-bit 結果
    rounded = (product + 128) >> 8   # 四捨五入右移 8 bits
    return min(255, rounded)         # 壓在 8-bit 範圍內


VS = 32

#---------------------------------------------------A 矩陣---------------------------------------------------
A = []
for i in range(M):
    row = []
    for j in range(K):
            if i>32:
                row.append(i-32)
            elif i>16:
                row.append(i-16)
            else: 
                row.append(i)
    A.append(row)
# print("Matrix A:\n", np.array(A))

# 一維陣列表示法
A_1D = []
for i in range(M):
    for j in range(K):
        A_1D.append(A[M-1-i][K-1-j])
# print("Matrix A in 1D:\n", np.array(A_1D))

verilog_str = "A_in = {\n        "
verilog_str += ", ".join([f"8'd{x}" for x in A_1D])
verilog_str += "\n    };\nend"
# print(verilog_str)
    
#---------------------------------------------A 矩陣-------------------------------------------- #
#---------------------------------------------------B 矩陣---------------------------------------------------
B = []
for i in range(K):
    row = []
    for j in range(N):
            if j>32:
                row.append(j-32)
            elif j>16:
                row.append(j-16)
            else: 
                row.append(j)   
    B.append(row)
# print("Matrix B:\n", np.array(B))

# 一維陣列表示法
B_1D = []
for i in range(K):
    for j in range(N):
        B_1D.append(B[K-1-i][N-1-j])
# print("Matrix B in 1D:\n", np.array(B_1D))

# 生成 Verilog B_in
verilog_str = "B_in = {\n        "
verilog_str += ", ".join([f"8'd{x}" for x in B_1D])
verilog_str += "\n    };\nend"

# 輸出結果
# print(verilog_str)
#---------------------------------------------------B 矩陣---------------------------------------------------
#---------------------------------------------C 矩陣-------------------------------------------- #
C = np.dot(A, B)
# print("Matrix C:\n", np.array(C))

C_per_m_scale = []
for m in range(M):
    row = []
    for n in range(N):
        row.append(min(m+n, 127))
    C_per_m_scale.append(row)
# print("C_per_m_scale:\n", np.array(C_per_m_scale))
# 一維陣列表示法 (和 A, B 一樣的展平方式)
C_per_m_scale_1D = []
for i in range(M):
    for j in range(N):
        C_per_m_scale_1D.append(C_per_m_scale[M-1-i][N-1-j])

# 生成 Verilog C_out
verilog_str = "C_out = {\n        "
verilog_str += ", ".join([f"16'd{x}" for x in C_per_m_scale_1D])
verilog_str += "\n    };\nend"
# print(verilog_str)


#---------------------------------------------C scaling-------------------------------------------- #
for i in range(M):
    for j in range(N):
        C[i][j] = C[i][j] * C_per_m_scale[i][j]
    # print("Matrix C after scaling row {}:\n".format(i), C[i])
# print("Matrix C after scaling:\n", C)

# 一維陣列表示法 (和 A, B 一樣的展平方式)
C_1D = []
for i in range(M):
    for j in range(N):
        C_1D.append(C[M-1-i][N-1-j])

# 生成 Verilog C_out
verilog_str = "C_out = {\n        "
verilog_str += ", ".join([f"40'd{x}" for x in C_1D])
verilog_str += "\n    };\nend"
# print(verilog_str)

#---------------------------------------------C bias-------------------------------------------- #
bias = []   
for i in range(M):
    row = []
    for j in range(N):
        row.append(-min(i^2-j+10, 127)*256)
    bias.append(row)
    # print("bias row {}:\n".format(i), np.array(row))
# print("bias:\n", np.array(bias))
# 一維陣列表示法
bias_1D = []
for i in range(M):
    for j in range(N):
        bias_1D.append(bias[M-1-i][N-1-j])

# 生成 Verilog C_out
verilog_str = "bias = {\n        "
verilog_str += ", ".join([f"-16'd{abs(x)}" if x < 0 else f"16'd{x}" for x in bias_1D])
verilog_str += "\n    };\nend"
# print(verilog_str)


for i in range(M):
    for j in range(N):
        C[i][j]  = C[i][j] + bias[i][j]
    # print("Matrix C after adding bias row {}:\n".format(i), C[i])
# print("Matrix C after adding bias:\n", C)    

# 一維陣列表示法 (和 A, B 一樣的展平方式)
C_1D = []
for i in range(M):
    for j in range(N):
        C_1D.append(C[M-1-i][N-1-j])

# 生成 Verilog C_out
verilog_str = "C_out = {\n        "
verilog_str += ", ".join([f"-40'd{abs(x)}" if x < 0 else f"40'd{x}" for x in C_1D])
verilog_str += "\n    };\nend"
# print(verilog_str)

#---------------------------------------------C ReLU-------------------------------------------- #
for i in range(M):
    for j in range(N):
        if C[i][j] < 0:
            C[i][j] = 0
    print("Matrix C after ReLU row {}:\n".format(i), C[i])
    
# 一維陣列表示法 (和 A, B 一樣的展平方式)
C_1D = []
for i in range(M):
    for j in range(N):
        C_1D.append(C[M-1-i][N-1-j])

# 生成 Verilog C_out
verilog_str = "C_out = {\n        "
verilog_str += ", ".join([f"-40'd{abs(x)}" if x < 0 else f"40'd{x}" for x in C_1D])
verilog_str += "\n    };\nend"
# print(verilog_str)
   
   
   
   
   
   
   
   
   
#--------------------------------------------------
# softmax test
#--------------------------------------------------  
   
   
   
   
   
   
   
   
   
   
   
# M = 4
# N = 4
i_2D = C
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
        if diff < -10:
            val = 0
        else:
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
# print(verilog_str)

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
# print(verilog_str)

print(len(o_2D))



"""
a1:
In:   2 (Q8.0=00000010)  →  Out: Q0.8=  0 (0.0000)  bin=00000000
In:   8 (Q8.0=00001000)  →  Out: Q0.8=  0 (0.0000)  bin=00000000
In:  24 (Q8.0=00011000)  →  Out: Q0.8=171 (0.6680)  bin=10101011
In:  23 (Q8.0=00010111)  →  Out: Q0.8= 85 (0.3320)  bin=01010101

a2:
In: 255 (Q8.0=11111111)  →  Out: Q0.8=197 (0.7695)  bin=11000101
In: 253 (Q8.0=11111101)  →  Out: Q0.8= 49 (0.1914)  bin=00110001
In: 250 (Q8.0=11111010)  →  Out: Q0.8=  6 (0.0234)  bin=00000110
In: 249 (Q8.0=11111001)  →  Out: Q0.8=  3 (0.0117)  bin=00000011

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