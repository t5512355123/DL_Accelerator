import numpy as np
# M = 4
# N = 4
# i_2D = [[2,8,24,23],
#         [255,255,255,249],
#         [50,51,52,53],
#         [100,101,102,103]]

import numpy as np

def softmax_base2_q8(i_2D, chunk_bits=8):
    """
    Base-2 softmax, simulate hardware using right-shift
    Input: i_2D, list of lists, integers 0~255 (Q8.0)
    Output: o_2D, list of lists, integers 0~255 (Q0.8)
    """
    i_2D = np.array(i_2D, dtype=int)
    M, N = i_2D.shape
    o_2D = []

    for r in range(M):
        row = i_2D[r]
        max_val = max(row)

        # 模擬 exp2 using right shift
        exp2 = []
        for x in row:
            diff = max_val - x
            if diff >= chunk_bits:
                val = 0
            else:
                val = 1 << (chunk_bits - 1 - diff)  # Q0.8, 最大為 128
            exp2.append(val)

        s = sum(exp2)
        sm_q8 = []
        for val in exp2:
            # 四捨五入模擬硬體
            q = (val * 256 + (s // 2)) // s if s != 0 else 0
            if q > 255:
                q = 255
            sm_q8.append(q)

        o_2D.append(sm_q8)

    return o_2D
def matrix_to_verilog_save(matrix, filename="verilog_arrays.txt", bitwidth=8, name="A_in"):
    """
    將矩陣轉成 Verilog 初始化字串，印出並寫入 txt 檔案（累加模式）。
    負數會用 -<bit>'d<number> 格式。

    參數：
    - matrix: numpy array、list 或 scalar
    - filename: str，要寫入的 txt 檔案名稱
    - bitwidth: int，Verilog 位元寬度（預設 8）
    - name: str，Verilog 陣列名稱（預設 "A_in"）
    """
    # 統一轉成 numpy array
    matrix = np.array(matrix)

    # 處理 scalar：變成一維長度 1
    if matrix.ndim == 0:
        matrix = matrix.reshape(1)

    if matrix.ndim == 1:
        M, K = 1, len(matrix)
        matrix = matrix.reshape(1, K)
    elif matrix.ndim == 2:
        M, K = matrix.shape
    else:
        raise ValueError("matrix_to_verilog_save 只支援 scalar、1D 或 2D 陣列")
    
    # 一維展平 (從右下角開始)
    A_1D = [matrix[M-1-i][K-1-j] for i in range(M) for j in range(K)]
    
    # 生成 Verilog 字串
    verilog_str = f"{name} = {{\n        "
    elements = []
    for x in A_1D:
        if x < 0:
            elements.append(f"-{bitwidth}'d{abs(int(x))}")
        else:
            elements.append(f"{bitwidth}'d{int(x)}")
    
    verilog_str += ", ".join(elements)
    verilog_str += "\n    };\n\n"
    
    # 寫入 txt 檔案（附加模式）
    with open(filename, "a") as f:
        f.write(verilog_str)

M = 64
N = 64
# string = "121 69 232 196 7 64 77 36 61 62 170 21 125 251 40 231 147 30 169 229 114 60 15 255 74 11 206 52 16 162 173 116 82 27 60 173 122 169 117 134 162 89 158 56 159 86 134 95 66 31 248 205 127 158 25 170 0 230 241 41 203 63 13 102"
# i_2D = []
# i_row = [int(x) for x in string.split()]
# i_2D.append(i_row)

i_2D = np.random.randint(0, 255, size=(M, N)).tolist()

o_2D = softmax_base2_q8(i_2D)
matrix_to_verilog_save(o_2D, bitwidth=8, name="o_golden")
matrix_to_verilog_save(i_2D, bitwidth=8, name="i_1D")
# print("Input Matrix (Q8.0):")
# print(np.array(i_2D))
# #----------------------------------
# # softmax using 2 base
# #----------------------------------
# o_2D = []

# for r in range(len(i_2D)):
#     row = i_2D[r]

#     # 1. 找最大值
#     max_val = row[0]
#     for i in range(1, len(row)):
#         if row[i] > max_val:
#             max_val = row[i]

#     # 2. 計算 2^(x - max)
#     exp2 = []
#     for i in range(len(row)):
#         diff = row[i] - max_val
#         val = 2 ** diff  # base 2
#         exp2.append(val)

#     # 3. 求和
#     s = 0.0
#     for i in range(len(exp2)):
#         s += exp2[i]

#     # 4. 正規化並轉成 Q0.8
#     sm_q8 = []
#     for i in range(len(exp2)):
#         if s == 0:
#             p = 0.0
#         else:
#             p = exp2[i] / s
#         q = int(round(p * 256))  # Q0.8 scaling
#         if q > 255:
#             q = 255
#         sm_q8.append(q)

#     o_2D.append(sm_q8)

# # 5. 顯示結果
# for r in range(len(o_2D)):
#     print(f"a{r+1}:")
#     for i in range(len(i_2D[r])):
#         in_val = i_2D[r][i]
#         in_bin = format(in_val, '08b')  # Q8.0 binary
#         out_int = o_2D[r][i]
#         out_float = out_int / 256
#         out_bin = format(out_int, '08b')  # Q0.8 binary
#         print(f"In: {in_val:>3} (Q8.0={in_bin})  →  Out: Q0.8={out_int:3d} ({out_float:6.4f})  bin={out_bin}")
#     print()

# #----------------------------------
# # 產生 Verilog 測試矩陣
# #----------------------------------

# i_1D = []
# for i in range(M):
#     for j in range(N):
#         i_1D.append(i_2D[M-1-i][N-1-j])
# # print("i_1D:\n", np.array(i_1D))

# verilog_str = "i_1D = {\n        "
# verilog_str += ", ".join([f"8'd{x}" for x in i_1D])
# verilog_str += "\n    };\nend"
# print(verilog_str)

# #----------------------------------
# # verilog output matrix
# #----------------------------------
# o_1D = []
# for i in range(M):
#     for j in range(N):
#         o_1D.append(o_2D[M-1-i][N-1-j])
# # print("i_1D:\n", np.array(i_1D))

# verilog_str = "o_1D = {\n        "
# verilog_str += ", ".join([f"8'd{x}" for x in o_1D])
# verilog_str += "\n    };\nend"
# print(verilog_str)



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