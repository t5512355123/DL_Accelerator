import numpy as np
import random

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
def quantize_to_8bit(matrix, mode='per_row', bank=1):
    """
    將 40-bit 整數矩陣量化為 8-bit。
    支援三種模式: 'per_row', 'per_matrix', 'per_bank'。
    
    Parameters:
        matrix (np.ndarray): shape = (n_rows, n_cols)，40-bit整數矩陣
        mode (str): 'per_row' | 'per_matrix' | 'per_bank'
        bank (int): 當 mode='per_bank' 時，一列被分成多少 bank
    
    Returns:
        q_matrix (np.ndarray): 8-bit 量化後矩陣 (uint8)
        scales   (np.ndarray or float): 量化尺度
        mins     (np.ndarray or float): 最小值
        deq_matrix (np.ndarray): 反量化後矩陣 (float)
        error_percent (np.ndarray or float): 誤差百分比 (%)
    """
    matrix = np.array(matrix, dtype=np.int64)
    n_rows, n_cols = matrix.shape

    if mode not in ['per_row', 'per_matrix', 'per_bank']:
        raise ValueError("mode 必須是 'per_row', 'per_matrix' 或 'per_bank'")

    q_matrix = np.zeros((n_rows, n_cols), dtype=np.uint8)
    deq_matrix = np.zeros_like(matrix, dtype=np.float64)

    # === per-row 模式 ===
    if mode == 'per_row':
        scales = np.zeros(n_rows, dtype=np.uint16)
        mins = np.zeros(n_rows, dtype=np.uint16)
        error_percent = np.zeros(n_rows)

        for i in range(n_rows):
            row = matrix[i, :]
            rmin, rmax = row.min(), row.max()
            mins[i] = rmin
            scales[i] = (rmax - rmin) / 255 if rmax != rmin else 1.0
            scales[i] = int(scales[i])
            
            q_row = np.round((row - rmin) / scales[i])
            q_matrix[i, :] = np.clip(q_row, 0, 255)

            deq_row = q_matrix[i, :] * scales[i] + rmin
            deq_matrix[i, :] = deq_row

            mae = np.mean(np.abs(deq_row - row))
            max_abs = np.max(np.abs(row))
            error_percent[i] = (mae / max_abs * 100) if max_abs != 0 else 0.0

    # === per-matrix 模式 ===
    elif mode == 'per_matrix':
        rmin, rmax = matrix.min(), matrix.max()
        mins = rmin
        scales = (rmax - rmin) / 255 if rmax != rmin else 1.0
        scales = int(scales)

        q_matrix = np.round((matrix - rmin) / scales)
        q_matrix = np.clip(q_matrix, 0, 255)

        deq_matrix = q_matrix * scales + rmin

        mae = np.mean(np.abs(deq_matrix - matrix))
        max_abs = np.max(np.abs(matrix))
        error_percent = (mae / max_abs * 100) if max_abs != 0 else 0.0

    # === per-bank 模式 ===
    else:
        if n_cols % bank != 0:
            raise ValueError(f"列長 {n_cols} 必須能被 bank 數 {bank} 整除")
        cols_per_bank = n_cols // bank

        scales = np.zeros((n_rows, bank), dtype=np.uint16)
        mins = np.zeros((n_rows, bank), dtype=np.uint16)
        error_percent = np.zeros((n_rows, bank))

        for i in range(n_rows):
            for b in range(bank):
                start = b * cols_per_bank
                end = start + cols_per_bank
                seg = matrix[i, start:end]

                rmin, rmax = seg.min(), seg.max()
                mins[i, b] = rmin
                scales[i, b] = (rmax - rmin) / 255 if rmax != rmin else 1.0
                scales[i, b] = int(scales[i, b])

                q_seg = np.round((seg - rmin) / scales[i, b])
                q_matrix[i, start:end] = np.clip(q_seg, 0, 255)

                deq_seg = q_matrix[i, start:end] * scales[i, b] + rmin
                deq_matrix[i, start:end] = deq_seg

                mae = np.mean(np.abs(deq_seg - seg))
                max_abs = np.max(np.abs(seg))
                error_percent[i, b] = (mae / max_abs * 100) if max_abs != 0 else 0.0
    
    return q_matrix, scales, mins, deq_matrix, error_percent
def matrix_to_verilog_save(matrix, filename="verilog_arrays.txt", bitwidth=8, name="A_in"):
    """
    將矩陣轉成 Verilog 初始化字串，印出並寫入 txt 檔案（累加模式）。
    負數會用 -<bit>'d<number> 格式。

    參數：
    - matrix: numpy array 或 Python list，矩陣資料
    - filename: str，要寫入的 txt 檔案名稱
    - bitwidth: int，Verilog 位元寬度（預設 8）
    - name: str，Verilog 陣列名稱（預設 "A_in"）
    """
    if matrix.ndim == 1:
        M, K = 1, len(matrix)
        matrix = matrix.reshape(1, K)
    elif matrix.ndim == 2:
        M, K = matrix.shape
    else:
        raise ValueError("matrix_to_verilog_save 只支援 1D 或 2D 陣列")
    
    # 一維展平 (從右下角開始)
    A_1D = [matrix[M-1-i][K-1-j] for i in range(M) for j in range(K)]
    
    # 生成 Verilog 字串
    verilog_str = f"{name} = {{\n        "
    elements = []
    for x in A_1D:
        if x < 0:
            elements.append(f"-{bitwidth}'d{abs(x)}")
        else:
            elements.append(f"{bitwidth}'d{x}")
    
    verilog_str += ", ".join(elements)
    verilog_str += "\n    };\n\n"
    
    # 印出
    # print(verilog_str)
    
    # 寫入 txt 檔案（附加模式）
    with open(filename, "a") as f:
        f.write(verilog_str) 
def truncate_u40_to_u16(matrix: np.ndarray) -> np.ndarray:
    """
    將 40-bit unsigned 整數矩陣截斷成 16-bit unsigned（保留低 16 bits）

    Parameters:
        matrix (np.ndarray): 任意形狀的整數矩陣，元素需在 40-bit unsigned 範圍內 (0 ~ 2^40 - 1)
    
    Returns:
        np.ndarray: uint16 的截斷矩陣
    """
    # 保留低 16 bits
    truncated = matrix & 0xFFFF

    # 轉成 unsigned 16-bit
    return truncated.astype(np.uint16)
def softmax_base2_quant(C):
    """
    對每一 row 做 base-2 softmax，並量化成 Q0.8 (0~255)
    C: 2D list 或 numpy.ndarray
    
    return: numpy.ndarray (uint8)
    """

    C = np.array(C, dtype=float)  # 先轉 numpy
    rows, cols = C.shape
    output = np.zeros((rows, cols), dtype=np.uint8)

    for r in range(rows):
        row = C[r]

        # 1. 找最大值
        max_val = np.max(row)

        # 2. 計算 2^(x - max)，若差值 < -10 則結果=0
        diffs = row - max_val
        exp2 = np.where(diffs < -10, 0.0, np.power(2.0, diffs))

        # 3. 求和
        s = np.sum(exp2)

        # 4. Softmax + Q0.8 量化
        if s == 0:
            q_row = np.zeros(cols, dtype=np.uint8)
        else:
            probs = exp2 / s
            q_row = np.round(probs * 256).astype(int)
            q_row = np.clip(q_row, 0, 255).astype(np.uint8)

        output[r] = q_row

    return output

if mode =="INT8":
    VS = 32
    
    #---------------------------------------------------A 矩陣---------------------------------------------------
    A = np.random.randint(0, 255, size=(M, K))
    matrix_to_verilog_save(A, bitwidth=8, name="A_in_int8")
    #---------------------------------------------------B 矩陣---------------------------------------------------
    B = np.random.randint(0, 255, size=(K, N))
    matrix_to_verilog_save(B, bitwidth=8, name="B_in_int8")
    #---------------------------------------------------C 矩陣---------------------------------------------------
    C = np.dot(A, B)
    matrix_to_verilog_save(C, bitwidth=24, name="C_golden_int8")
    #---------------------------------------------C scaling factors----------------------------------------------
    C_per_m_scale = []
    for m in range(M):
        row = []
        for n in range(N):
            row.append(min(m+n, 127))
        C_per_m_scale.append(row)
    matrix_to_verilog_save(np.array(C_per_m_scale), bitwidth=16, name="M_scale_int8_in")
    
    for i in range(M):
        for j in range(N):
            C[i][j] = C[i][j] * C_per_m_scale[i][j]
    matrix_to_verilog_save(C, bitwidth=40, name="C_golden_scale_int8")
    
    #---------------------------------------------C bias-------------------------------------------- #
    bias = np.random.randint(-32768, 32768, size=(M, N))
    matrix_to_verilog_save(np.array(bias), bitwidth=16, name="M_bias_int8_in")
    
    for i in range(M):
        for j in range(N):
            C[i][j]  = C[i][j] + bias[i][j]
    matrix_to_verilog_save(C, bitwidth=40, name="C_golden_bias_int8")
    
    #---------------------------------------------C ReLU-------------------------------------------- #
    for i in range(M):
        for j in range(N):
            if C[i][j] < 0:
                C[i][j] = 0
    matrix_to_verilog_save(C, bitwidth=40, name="C_golden_ReLU_int8")
    
    
    print("BEFORE TRUNC C:",C )
    #Truncate C to 16-bit unsigned
    C = truncate_u40_to_u16(C)
    print("TRUNC C:",C )
    matrix_to_verilog_save(C, bitwidth=16, name="C_golden_TRUNC_int8")
    
    #---------------------------------------------C quantization-------------------------------------------- #
    q_row, s_row, m_row, d_row, e_row = quantize_to_8bit(C, mode='per_row')
    C = q_row
    matrix_to_verilog_save(q_row, bitwidth=8, name="C_golden_QUAN_int8")
    matrix_to_verilog_save(s_row, bitwidth=16, name="C_golden_SCALE_int8")
    matrix_to_verilog_save(m_row, bitwidth=16, name="C_golden_MIN_int8")
    
    print("Quan",q_row)
    print("Scale",s_row)
    print("Min",m_row)
    
    #---------------------------------------------C softmax-------------------------------------------- #
    C_softmax = softmax_base2_quant(C)
    
    matrix_to_verilog_save(C_softmax, bitwidth=8, name="C_golden_softmax_int8")
    
    print(len(C_softmax))
   