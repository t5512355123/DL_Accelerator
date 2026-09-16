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
        matrix (np.ndarray or list): shape = (n_rows, n_cols)，40-bit 整數矩陣
        mode (str): 'per_row' | 'per_matrix' | 'per_bank'
        bank (int): 當 mode='per_bank' 時，一列被分成多少 bank
    
    Returns:
        q_matrix      (np.ndarray, uint8): 8-bit 量化後矩陣
        scales_int    (np.ndarray or int): 整數化後的 scale（給硬體用）
        mins_int      (np.ndarray or int): 每 row / bank / matrix 的最小值（整數）
        deq_matrix    (np.ndarray, float64): 用「浮點 scale」反量化後矩陣（僅用來分析誤差）
        error_percent (np.ndarray or float): 誤差百分比 (%)
    """
    matrix = np.array(matrix, dtype=np.int64)
    n_rows, n_cols = matrix.shape

    if mode not in ['per_row', 'per_matrix', 'per_bank']:
        raise ValueError("mode 必須是 'per_row', 'per_matrix' 或 'per_bank'")

    # 量化後的 8-bit 矩陣（硬體對應）
    q_matrix = np.zeros((n_rows, n_cols), dtype=np.uint8)
    # 反量化後的矩陣（用來分析誤差，float）
    deq_matrix = np.zeros_like(matrix, dtype=np.float64)

    # === per-row 模式 ===
    if mode == 'per_row':
        # 給硬體用的整數 mins / scales
        mins_int = np.zeros(n_rows, dtype=np.int64)
        scales_int = np.zeros(n_rows, dtype=np.int64)
        # 每 row 一個誤差百分比
        error_percent = np.zeros(n_rows, dtype=np.float64)

        for i in range(n_rows):
            row = matrix[i, :]

            rmin = int(row.min())
            rmax = int(row.max())
            mins_int[i] = rmin

            if rmax == rmin:
                # 整 row 都是一樣的值 → 量化後全 0，反量化全 rmin，誤差為 0
                scales_int[i] = 1  # 隨便給一個非 0，避免硬體除以 0
                q_matrix[i, :] = 0
                deq_matrix[i, :] = rmin
                error_percent[i] = 0.0
                continue

            # 浮點 scale（理論上最合理的步長）
            scale_float = (rmax - rmin) / 255.0
            # 給硬體用的整數 scale：round 並且至少為 1
            scale_int = max(1, int(round(scale_float)))
            scales_int[i] = scale_int

            # 先用浮點 scale 計算 q（避免 int(scale) 帶來的誤差過大）
            q_row = np.round((row - rmin) / scale_float)
            q_row = np.clip(q_row, 0, 255)
            q_matrix[i, :] = q_row.astype(np.uint8)

            # 用「浮點 scale」反量化來估計真實誤差
            deq_row = q_matrix[i, :].astype(np.float64) * scale_float + rmin
            deq_matrix[i, :] = deq_row

            mae = np.mean(np.abs(deq_row - row))
            max_abs = np.max(np.abs(row))
            error_percent[i] = (mae / max_abs * 100) if max_abs != 0 else 0.0

    # === per-matrix 模式 ===
    elif mode == 'per_matrix':
        rmin = int(matrix.min())
        rmax = int(matrix.max())
        mins_int = rmin

        if rmax == rmin:
            scales_int = 1
            q_matrix[:, :] = 0
            deq_matrix[:, :] = rmin
            error_percent = 0.0
        else:
            scale_float = (rmax - rmin) / 255.0
            scale_int = max(1, int(round(scale_float)))
            scales_int = scale_int

            q = np.round((matrix - rmin) / scale_float)
            q = np.clip(q, 0, 255)
            q_matrix[:, :] = q.astype(np.uint8)

            deq_matrix[:, :] = q_matrix.astype(np.float64) * scale_float + rmin

            mae = np.mean(np.abs(deq_matrix - matrix))
            max_abs = np.max(np.abs(matrix))
            error_percent = (mae / max_abs * 100) if max_abs != 0 else 0.0

    # === per-bank 模式 ===
    else:  # mode == 'per_bank'
        if n_cols % bank != 0:
            raise ValueError(f"列長 {n_cols} 必須能被 bank 數 {bank} 整除")

        cols_per_bank = n_cols // bank

        mins_int = np.zeros((n_rows, bank), dtype=np.int64)
        scales_int = np.zeros((n_rows, bank), dtype=np.int64)
        error_percent = np.zeros((n_rows, bank), dtype=np.float64)

        for i in range(n_rows):
            for b in range(bank):
                start = b * cols_per_bank
                end = start + cols_per_bank
                seg = matrix[i, start:end]

                rmin = int(seg.min())
                rmax = int(seg.max())
                mins_int[i, b] = rmin

                if rmax == rmin:
                    scales_int[i, b] = 1
                    q_matrix[i, start:end] = 0
                    deq_matrix[i, start:end] = rmin
                    error_percent[i, b] = 0.0
                    continue

                scale_float = (rmax - rmin) / 255.0
                scale_int = max(1, int(round(scale_float)))
                scales_int[i, b] = scale_int

                q_seg = np.round((seg - rmin) / scale_float)
                q_seg = np.clip(q_seg, 0, 255)
                q_matrix[i, start:end] = q_seg.astype(np.uint8)

                deq_seg = q_matrix[i, start:end].astype(np.float64) * scale_float + rmin
                deq_matrix[i, start:end] = deq_seg

                mae = np.mean(np.abs(deq_seg - seg))
                max_abs = np.max(np.abs(seg))
                error_percent[i, b] = (mae / max_abs * 100) if max_abs != 0 else 0.0

    return q_matrix, scales_int, mins_int, deq_matrix, error_percent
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
def truncate_u40_to_u16(matrix: np.ndarray) -> np.ndarray:
    """
    將 40-bit unsigned 整數矩陣轉成 16-bit unsigned，使用飽和運算。

    飽和規則：
        < 0       → 0
        > 0xFFFF  → 0xFFFF
    """
    # 轉成 int64 避免 overflow
    mat = matrix.astype(np.int64)

    # 飽和裁切
    mat = np.clip(mat, 0, 0xFFFF)

    return mat.astype(np.uint16)
def truncate_to_u8(matrix: np.ndarray) -> np.ndarray:
    """
    將任意形狀的整數矩陣截斷成 8-bit unsigned（含飽和）

    飽和規則：
        < 0     → 0
        > 255   → 255
    """
    mat = matrix.astype(np.int64)

    # 飽和到 0~255
    mat = np.clip(mat, 0, 255)

    return mat.astype(np.uint8)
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
def generate_random_q16_scale(M, N, low=0.0, high=1.0, seed=None):
    """
    產生隨機 scale factor，並輸出：
    1. C_scale_verilog (Q0.16 的整數形式)
    2. C_scale_real    (由 Q0.16 還原出的 float)

    low, high：scale factor 的隨機範圍
    seed：指定隨機種子（可 repeat）
    """
    if seed is not None:
        np.random.seed(seed)

    # 產生隨機浮點矩陣
    scale_float = np.random.uniform(low, high, (M, N))

    # 轉 Q0.16 格式（16 fractional bits）
    C_scale_verilog = np.round(scale_float * (1 << 16)).astype(np.int64)

    # 還原成真正的 float（看精度）
    C_scale_real = C_scale_verilog.astype(np.float64) / (1 << 16)

    return C_scale_verilog, C_scale_real
def compare_error_percent(mat_dequant, mat_ref):
    """
    比較兩個矩陣的百分比誤差：
        一般：error = (dequant - ref) / ref * 100
        ref = 0：
            - 若 dequant = 0 → error = 0
            - 若 dequant != 0 → error = abs(dequant) * 100  (避免無限大)
    """
    mat_dequant = np.array(mat_dequant, dtype=np.float64)
    mat_ref     = np.array(mat_ref, dtype=np.float64)

    error_matrix = np.zeros_like(mat_ref, dtype=np.float64)

    # Case 1: ref != 0 → 使用正常比例誤差
    nonzero_mask = (mat_ref != 0)
    error_matrix[nonzero_mask] = (
        (mat_dequant[nonzero_mask] - mat_ref[nonzero_mask]) / mat_ref[nonzero_mask]
    ) * 100.0

    # Case 2: ref == 0
    zero_mask = ~nonzero_mask

    # ref=0 & dequant=0 → error = 0
    both_zero = zero_mask & (mat_dequant == 0)
    error_matrix[both_zero] = 0.0

    # ref=0 & dequant!=0 → error = |dequant| * 100
    nonzero_dequant = zero_mask & (mat_dequant != 0)
    error_matrix[nonzero_dequant] = np.abs(mat_dequant[nonzero_dequant]) * 100.0

    avg_error = np.mean(np.abs(error_matrix))
    return error_matrix, avg_error
def print_and_save_matrix(matrix, filename, title=None):
    if title is not None:
        print(title)
    with open(filename, "w", encoding="utf-8") as f:
        if title is not None:
            f.write(title + "\n")
        for row in matrix:
            line = " ".join(str(x) for x in row)
            print(line)
            f.write(line + "\n")
def save_matrix_fixed_width(matrix, filename):
    # 找出矩陣中最寬的欄位（數字轉字串後的最大長度）
    max_width = max(len(str(x)) for row in matrix for x in row)

    with open(filename, "w") as f:
        for row in matrix:
            row_str = ", ".join(str(x).rjust(max_width) for x in row)
            f.write(row_str + "\n")

error = []
for i in range(1):

    if mode =="INT8":
        VS = 32    
        #---------------------------------------------------A 矩陣---------------------------------------------------
        A = np.random.randint(0, 255, size=(M, K))
        matrix_to_verilog_save(A, bitwidth=8, name="A_in_int8")
        #---------------------------------------------------B 矩陣---------------------------------------------------
        B = np.random.randint(0, 255, size=(K, N))
        matrix_to_verilog_save(B, bitwidth=8, name="B_in_int8")
        #---------------------------------------------------C 矩陣---------------------------------------------------
        C = np.dot(A, B).astype(np.int64)
        matrix_to_verilog_save(C, bitwidth=24, name="C_golden_int8")
        #---------------------------------------------C scaling factors----------------------------------------------
        C_per_m_scale , C_per_m_scale_real = generate_random_q16_scale(M, N, low=0.0, high=0.00001, seed= random.randint(0, 10000))
        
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
        
        
        #---------------------------------------------C truncation-------------------------------------------- #
        C_trunc = truncate_u40_to_u16(C)
        C_trunc_8b = truncate_to_u8(C)
        C = truncate_u40_to_u16(C)

        matrix_to_verilog_save(C, bitwidth=16, name="C_golden_TRUNC16_int8")
        matrix_to_verilog_save(C_trunc_8b, bitwidth=8, name="C_golden_TRUNC8_int8")
        
        #---------------------------------------------C quantization-------------------------------------------- #
        q_row, s_row, m_row, d_row, e_row = quantize_to_8bit(C, mode='per_row')
        q_mat, s_mat, m_mat, d_mat, e_mat = quantize_to_8bit(C, mode='per_matrix')
        q_bank, s_bank, m_bank, d_bank, e_bank = quantize_to_8bit(C, mode='per_bank', bank=16)
        C = q_row
        matrix_to_verilog_save(q_row, bitwidth=8, name="C_golden_QUAN_int8")
        matrix_to_verilog_save(s_row, bitwidth=16, name="C_golden_SCALE_int8")
        matrix_to_verilog_save(m_row, bitwidth=16, name="C_golden_MIN_int8")
        
        #---------------------------------------------C softmax-------------------------------------------- #
        C_softmax = softmax_base2_q8(C_trunc_8b)
        # print(C_softmax)
        
        matrix_to_verilog_save(C_softmax, bitwidth=8, name="C_golden_softmax_int8")
        # print_and_save_matrix(C_softmax, "C_softmax.txt", title="C softmax")
        
        #==========
        #誤差分析
        #==========
        error_matrix, avg_error = compare_error_percent(d_row, C_trunc)
        print("Per_row:==========")
        print("Average Error:",avg_error, "%")
        print()
        
        # error_matrix, avg_error = compare_error_percent(d_mat, C_trunc)
        # print("Per_mat:==========")
        # print("Average Error:",avg_error, "%")
        # print()
        
        # error_matrix, avg_error = compare_error_percent(d_bank, C_trunc)
        # print("Per_bank:==========")
        # print("Average Error:",avg_error, "%")
        # print()
        error.append(avg_error)
    
    elif mode =="INT4":
        VS = 64
        #---------------------------------------------------A 矩陣---------------------------------------------------
        A = np.random.randint(0, 15, size=(M, K))
        matrix_to_verilog_save(A, bitwidth=4, name="A_in_int8")
        #---------------------------------------------------B 矩陣---------------------------------------------------
        B = np.random.randint(0, 15, size=(K, N))
        matrix_to_verilog_save(B, bitwidth=4, name="B_in_int8")
        #---------------------------------------------------C 矩陣---------------------------------------------------
        C = np.dot(A, B).astype(np.int64)
        matrix_to_verilog_save(C, bitwidth=24, name="C_golden_int8")
        #---------------------------------------------C scaling factors----------------------------------------------
        C_per_m_scale , C_per_m_scale_real = generate_random_q16_scale(M, N, low=0.0, high=0.8, seed= random.randint(0, 10000))
        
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
        
        
        #---------------------------------------------C truncation-------------------------------------------- #
        C_trunc = truncate_u40_to_u16(C)
        C_trunc_8b = truncate_to_u8(C)
        C = truncate_u40_to_u16(C)

        matrix_to_verilog_save(C, bitwidth=16, name="C_golden_TRUNC16_int8")
        matrix_to_verilog_save(C_trunc_8b, bitwidth=8, name="C_golden_TRUNC8_int8")
        
        #---------------------------------------------C quantization-------------------------------------------- #
        q_row, s_row, m_row, d_row, e_row = quantize_to_8bit(C, mode='per_row')
        q_mat, s_mat, m_mat, d_mat, e_mat = quantize_to_8bit(C, mode='per_matrix')
        q_bank, s_bank, m_bank, d_bank, e_bank = quantize_to_8bit(C, mode='per_bank', bank=16)
        C = q_row
        matrix_to_verilog_save(q_row, bitwidth=8, name="C_golden_QUAN_int8")
        matrix_to_verilog_save(s_row, bitwidth=16, name="C_golden_SCALE_int8")
        matrix_to_verilog_save(m_row, bitwidth=16, name="C_golden_MIN_int8")
        
        #---------------------------------------------C softmax-------------------------------------------- #
        C_softmax = softmax_base2_q8(C_trunc_8b)
        
        matrix_to_verilog_save(C_softmax, bitwidth=8, name="C_golden_softmax_int8")
        # print_and_save_matrix(C_softmax, "C_softmax.txt", title="C softmax")
        
        #==========
        #誤差分析
        #==========
        error_matrix, avg_error = compare_error_percent(d_row, C_trunc)
        print("Per_row:==========")
        print("Average Error:",avg_error, "%")
        print()
        
        # error_matrix, avg_error = compare_error_percent(d_mat, C_trunc)
        # print("Per_mat:==========")
        # print("Average Error:",avg_error, "%")
        # print()
        
        # error_matrix, avg_error = compare_error_percent(d_bank, C_trunc)
        # print("Per_bank:==========")
        # print("Average Error:",avg_error, "%")
        # print()
        error.append(avg_error)
       
    elif mode =="INT4_VSQ":
        VS = 64
        #---------------------------------------------------A 矩陣---------------------------------------------------
        A = np.random.randint(0, 15, size=(M, K))
        matrix_to_verilog_save(A, bitwidth=4, name="A_in_int8")
        #-------------
        A_VSQ = []
        VSQ_dim = int(K/VS)
        for i in range(M):
            row = []
            for j in range(VSQ_dim):
                row.append(random.randint(0, 127))
            A_VSQ.append(row) 
        matrix_to_verilog_save(np.array(A_VSQ), bitwidth=8, name="A_in_VSQ")     
        
        #---------------------------------------------------B 矩陣---------------------------------------------------
        B = np.random.randint(0, 15, size=(K, N))
        matrix_to_verilog_save(B, bitwidth=4, name="B_in_int8")
        #-------------
        B_VSQ = []
        for i in range(VSQ_dim):
            row = []
            for j in range(N):
                row.append(random.randint(0, 127))
            B_VSQ.append(row)    
        matrix_to_verilog_save(np.array(B_VSQ), bitwidth=8, name="B_in_VSQ")    
            
        #---------------------------------------------------C 矩陣---------------------------------------------------
        C = np.zeros((M, N), dtype=object)
        Collector = np.zeros((VL, AD), dtype=int)
        C_from_python = np.zeros((M, N), dtype=int)

        for m0 in range(0, M, VL):
            # 移動垂直軸
            for n0 in range(0, N, AD):
                # 移动Collector、歸零collector、移動水平軸
                Collector = np.zeros((VL, AD), dtype=int)

                for k0 in range(0, K, VS):
                    # 固定A_sub，直到AD掃完
                    A_sub = []
                    for i in range(VL):
                        row = []
                        for j in range(VS):
                            row.append(A[i+m0][j+k0])
                        A_sub.append(row)
                        
                    for ad0 in range(AD):
                        # 移动B_vec 
                        B_vec = []
                        for i in range(VS):
                            B_vec.append(B[i+k0][ad0+n0])
                            
                        # 四個vector lanes (硬體思考方式: 每個lane同時運算)
                        # Collector[vl][ad0] = Collector[vl][ad0] + sum(A_sub[vl][vs] * B_vec[vs] for vs in range(VS))
                        for vl in range(VL):
                            # 一個lane的累加器
                            sum1 = 0
                            for vs in range(VS):
                                # 硬體: 乘法器和加法器串接
                                sum1 = sum1 + (A_sub[vl][vs] * B_vec[vs])
                            sum1 = sum1 * vsq_round_to_8bit(A_VSQ[vl+m0][int(k0/64)],B_VSQ[int(k0/64)][ad0+n0])
                            Collector[vl][ad0] = saturating_add_24bit(Collector[vl][ad0], sum1)
                            
                # Collector寫回C_from_python
                for i in range(VL):
                    for j in range(AD):
                        C_from_python[i+m0][j+n0] = Collector[i][j]       
                        
        C = C_from_python
        matrix_to_verilog_save(C, bitwidth=24, name="C_golden_int8") 
        
        #---------------------------------------------C scaling factors----------------------------------------------
        C_per_m_scale , C_per_m_scale_real = generate_random_q16_scale(M, N, low=0.0, high=0.8, seed= random.randint(0, 10000))
        C = C.astype(object)
        C_per_m_scale = C_per_m_scale.astype(object)
        matrix_to_verilog_save(np.array(C_per_m_scale), bitwidth=16, name="M_scale_int8_in")
        
        for i in range(M):
            for j in range(N):
                C[i][j] = C[i][j] * C_per_m_scale[i][j]
        matrix_to_verilog_save(C, bitwidth=40, name="C_golden_scale_int8")
        # save_matrix_fixed_width(C, "C_scale.txt")
        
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
        
        
        #---------------------------------------------C truncation-------------------------------------------- #
        C_trunc = truncate_u40_to_u16(C)
        C_trunc_8b = truncate_to_u8(C)
        C = truncate_u40_to_u16(C)

        matrix_to_verilog_save(C, bitwidth=16, name="C_golden_TRUNC16_int8")
        matrix_to_verilog_save(C_trunc_8b, bitwidth=8, name="C_golden_TRUNC8_int8")
        
        
        #---------------------------------------------C quantization-------------------------------------------- #
        q_row, s_row, m_row, d_row, e_row = quantize_to_8bit(C, mode='per_row')
        q_mat, s_mat, m_mat, d_mat, e_mat = quantize_to_8bit(C, mode='per_matrix')
        q_bank, s_bank, m_bank, d_bank, e_bank = quantize_to_8bit(C, mode='per_bank', bank=16)
        C = q_row
        matrix_to_verilog_save(q_row, bitwidth=8, name="C_golden_QUAN_int8")
        matrix_to_verilog_save(s_row, bitwidth=16, name="C_golden_SCALE_int8")
        matrix_to_verilog_save(m_row, bitwidth=16, name="C_golden_MIN_int8")
        
        #---------------------------------------------C softmax-------------------------------------------- #
        C_softmax = softmax_base2_q8(C_trunc_8b)
        
        matrix_to_verilog_save(C_softmax, bitwidth=8, name="C_golden_softmax_int8")
        # print_and_save_matrix(C_softmax, "C_softmax.txt", title="C softmax")
        
        #==========
        #誤差分析
        #==========
        error_matrix, avg_error = compare_error_percent(d_row, C_trunc)
        print("Per_row:==========")
        print("Average Error:",avg_error, "%")
        print()
        
        # error_matrix, avg_error = compare_error_percent(d_mat, C_trunc)
        # print("Per_mat:==========")
        # print("Average Error:",avg_error, "%")
        # print()
        
        # error_matrix, avg_error = compare_error_percent(d_bank, C_trunc)
        # print("Per_bank:==========")
        # print("Average Error:",avg_error, "%")
        # print()
        error.append(avg_error)
      
print("=========")
print("Overall Average Percent Error:")
print(np.mean(error), "%")






