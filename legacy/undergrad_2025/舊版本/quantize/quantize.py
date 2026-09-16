import numpy as np
import random

# def quantize_to_8bit(matrix, mode='per_row', bank=1):
    # """
    # 將 40-bit 整數矩陣量化為 8-bit，支援 per_row / per_matrix / per_bank。
    # 量化結果做 0~255 飽和。
    # 反量化後計算整體平均誤差百分比。

    # Returns:
    #     q_matrix (uint8)
    #     scales   (int or array)
    #     mins     (int or array)
    #     deq_matrix (float)
    #     avg_error_percent (float)
    # """

    # matrix = matrix.astype(np.int64)
    # n_rows, n_cols = matrix.shape

    # q_matrix = np.zeros_like(matrix, dtype=np.uint8)
    # deq_matrix = np.zeros_like(matrix, dtype=np.float64)

    # # ---------- per_matrix ----------
    # if mode == 'per_matrix':
    #     rmin = int(matrix.min())
    #     rmax = int(matrix.max())
    #     scale = max(1, int(np.round((rmax - rmin) / 255)))

    #     # 量化 (含飽和)
    #     q = (matrix - rmin) / scale
    #     q = np.clip(np.round(q), 0, 255).astype(np.uint8)
    #     q_matrix[:] = q

    #     # 反量化
    #     deq_matrix[:] = q.astype(float) * scale + rmin

    #     scales = scale
    #     mins = rmin

    # # ---------- per_row ----------
    # elif mode == 'per_row':
    #     scales = np.zeros(n_rows, dtype=np.int64)
    #     mins = np.zeros(n_rows, dtype=np.int64)

    #     for r in range(n_rows):
    #         row = matrix[r]
    #         rmin = int(row.min())
    #         rmax = int(row.max())
    #         scale = max(1, int(np.round((rmax - rmin) / 255)))

    #         scales[r] = scale
    #         mins[r] = rmin

    #         # 量化 (含飽和)
    #         q_row = (row - rmin) / scale
    #         q_row = np.clip(np.round(q_row), 0, 255).astype(np.uint8)
    #         q_matrix[r] = q_row

    #         # 反量化
    #         deq_matrix[r] = q_row.astype(float) * scale + rmin

    # # ---------- per_bank ----------
    # elif mode == 'per_bank':
    #     assert n_cols % bank == 0, "每 row 的 col 數須能被 bank 整除"

    #     bank_size = n_cols // bank
    #     scales = np.zeros((n_rows, bank), dtype=np.int64)
    #     mins = np.zeros((n_rows, bank), dtype=np.int64)

    #     for r in range(n_rows):
    #         for b in range(bank):
    #             start = b * bank_size
    #             end = (b + 1) * bank_size
    #             block = matrix[r, start:end]

    #             rmin = int(block.min())
    #             rmax = int(block.max())
    #             scale = max(1, int(np.round((rmax - rmin) / 255)))

    #             mins[r, b] = rmin
    #             scales[r, b] = scale

    #             # 量化 (含飽和)
    #             q_block = (block - rmin) / scale
    #             q_block = np.clip(np.round(q_block), 0, 255).astype(np.uint8)
    #             q_matrix[r, start:end] = q_block

    #             # 反量化
    #             deq_matrix[r, start:end] = q_block.astype(float) * scale + rmin

    # else:
    #     raise ValueError("mode 必須為 'per_row', 'per_matrix', 或 'per_bank'")

    # # ---------- 計算平均誤差 ----------
    # eps = 1e-12  # 避免除以 0
    # error_percent = ((deq_matrix - matrix) / (matrix + eps)) * 100
    # avg_error_percent = np.mean(error_percent)

    # return q_matrix, scales, mins, deq_matrix, avg_error_percent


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

if __name__ == "__main__":
    # np.random.seed(random.randint(0,10000))
    matrix = np.random.randint(0, 2**39, size=(8, 8), dtype=np.int64)
    # print("原始矩陣（可直接複製貼上成 Python 陣列）：")
    # print(repr(matrix.tolist()))
    # print()
    
    # 8*8 範例矩陣
    # matrix = np.array([[25202428990, 478673133394, 408387749987, 348594083923, 484280954912, 133454617521, 361807085188, 441959560912], 
    #                    [359272997766, 173306059077, 386491147750, 474712938462, 425859531012, 169914056537, 65077251242, 355156648300], 
    #                    [399426920284, 491961985575, 134254684918, 435320355906, 369499724540, 473600916952, 287826940467, 70910058531], 
    #                    [160846801654, 378004850465, 119754875622, 31603049780, 518110878122, 457726674579, 287081580662, 120452877219], 
    #                    [163972432642, 213566965033, 503510545154, 393944285670, 30609210666, 443954985191, 419441932303, 181786361288], 
    #                    [314510917271, 400437734251, 73481542190, 69645289421, 400218573885, 420329880680, 280293935754, 454083967675], 
    #                    [308972650805, 81398368009, 246781782618, 375689636369, 298940835224, 171488658837, 36105958466, 143679436539], 
    #                    [137319073951, 347596567628, 25554308646, 271918642936, 81476539307, 88378408068, 357600136743, 339181254218]])
    matrix_to_verilog_save(matrix, bitwidth=40, name="i_1D")
    matrix = truncate_u40_to_u16(matrix)
    
    # matrix_to_verilog_save(matrix, bitwidth=16, name="i_1D_truncated")
    
    # 三種模式比較
    q_row, s_row, m_row, d_row, e_row = quantize_to_8bit(matrix, mode='per_row')
    q_mat, s_mat, m_mat, d_mat, e_mat = quantize_to_8bit(matrix, mode='per_matrix')
    q_bank, s_bank, m_bank, d_bank, e_bank = quantize_to_8bit(matrix, mode='per_bank', bank=2)

    avg_err_row = np.mean(e_row)
    avg_err_mat = np.mean(e_mat)
    avg_err_bank = np.mean(e_bank)

    # print("=== 平均誤差比較 (百分比) ===")
    print(f"Per-row     : {avg_err_row:.6f} %")
    print(f"Per-matrix  : {avg_err_mat:.6f} %")
    print(f"Per-bank(16): {avg_err_bank:.6f} %")
    
    matrix_to_verilog_save(q_row, bitwidth=8, name="o_golden")
    matrix_to_verilog_save(s_row, bitwidth=16, name="o_scale_golden")
    matrix_to_verilog_save(m_row, bitwidth=16, name="o_row_min_golden")
    print(e_row)
    # print(matrix)
    # print(m_row)
    # print(s_row)
    # print(q_row)