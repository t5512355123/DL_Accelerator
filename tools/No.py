import numpy as np

def generate_exp2_lut(entries=512, width=16, module_name="softmax_exp2_lut", working_dir="C:/Users/t5512/OneDrive/桌面/Google 雲端硬碟/working/lu/01_RTL"):
    """
    產生用於 Base-2 Online Softmax 的 2^(-R/N) LUT Verilog 模組
    entries: LUT 的深度 (例如 9-bit R 對應 512)
    width:   輸出的位元寬度 (建議 Q0.16)
    """
    
    # 計算位址位元數
    file_name = f"{module_name}.v"
    file_name = working_dir + "/" + file_name
    addr_width = int(np.ceil(np.log2(entries)))
    list1 = []
    
    with open(file_name, 'w') as f:
            
        print(f"// 自動產生的 Base-2 指數查表模組", file=f)
        print(f"// 函數內容: f(R) = 2^(-R/{entries})", file=f)
        print(f"// 輸出格式: Q0.{width} (無符號定點數)", file=f)
        print(f"module {module_name} (", file=f)
        print(f"    input  wire [{addr_width-1}:0] i_addr,", file=f)
        print(f"    output reg  [{width-1}:0] o_out", file=f)
        print(f");", file=f)
        print(f"", file=f)
        print(f"    always @(*) begin", file=f)
        print(f"        case(i_addr)", file=f)
        
        for r in range(entries):
            # 計算 2^(-r/entries)
            # 注意：當 r=0 時，值為 1.0，定點數表示為 (2^width - 1)
            val = 2**(-r / entries)
            
            # 轉換為定點數整數值
            max_val = (1 << width) - 1
            fixed_val = int(round(val * max_val))
            
            # 格式化為 16 進制字串
            hex_val = format(fixed_val, f'0{(width+3)//4}d')
            addr_hex = format(r, f'0{(addr_width+3)//4}d')
            
            print(f"            {addr_width}'d{addr_hex}: o_out = {width}'d{hex_val};", file=f)
            list1.append(int(hex_val, 10))
            
        print(f"            default: o_out = {width}'h0;", file=f)
        print(f"        endcase", file=f)
        print(f"    end", file=f)
        print(f"endmodule", file=f)
    
    # print(f"Verilog LUT 模組已產生並儲存為 {file_name}")
    return list1

exp2_lut = generate_exp2_lut()


# row59 = "      3082     14117     -9655      3966       435      1334      4493      3219     -3542      2261      1028     -2283     -4567     13016     -2028     -6128     -6382      2762     -4227     -5989     14631      2047     -3770      3917      1266      2344    -14461      3008       697     -8099     -8293     -3832      2598     -6381      7044     -8639      4101     -7600      3367      8484      5678      2439     14191       779     -3330     13258     -4672     -4929      -645     -2712     11709       834      1136     12805     -7880      6071     10897    -10783      7817     -6069      6858      8944    -16285     -1524     13390    -14548      2811      2668     -4514     11553      2426     -7066      -267      6510     -5103    -18359     -8021      3138    -18253     10201      6439     -6683      2686     -5839      4778     -4664     10024     14635    -10339      1124      -126     -5809     -5889     -7593     15095     -6788     -6087      8545     10685      8659     13538      8384       955      2298     -7127     -4481     -8710    -11214    -13589     -2021     -8131    -11568      3081     -6910      9712     10102     11630    -11142     -7724      8881      1668     -4785      1931       105     -5995     -1955     -4262     -3031"
row59 = """-3485  -2757  -1208  -7296   6480 -15343  -5955   1121   2258   2821
   -802  -2405 -10884   5845   8929  -5451   1282    990  -2039  -8468
  11874  -3703  -5328   2010   2313  12440  -8955   7333  -6138   4260
   2780   2467  11615  -5190   1584   5118 -11463  -6048  -9132  -8006
  -4825   5353 -15174   2610   5195 -10877 -12686   9456  17380   1286
  -5444   6954  -2840   9126    -42   3956  -3460 -18521   5845   7567
   7269   5112  11323  -4970  -1775   3376  11874    794  -7777   8394
   4634   1586  -1881   2736    421   7655   1421  -4690   4189  11406
   7156  -6885   1388  -3671     55  -3748   6011    -56  -3378 -24957
   7671 -11992  -3080   1868   6641   1982   3958   6122  11219 -12020
   6658  12640   3320  -2063   2957   9452  -6288   2199   6421    421
 -20092   4856   -310  10418   9051  -4574   7108   4744  -3281  11435
  -1546   2449 -14133   2457    662  -6363   -593  -5693"""
row59_arr = np.array(list(map(int, row59.split()))).reshape(1, -1).astype(np.int64)
# 轉回python list原生高精度整數
row59_arr = row59_arr.tolist()
# row59_arr = [int(x) for x in row59.split()]

# ====================================================
# 計算running sum
# ====================================================
# Need 65912
running_sum = 0 
max_val = -(1<<16)  # 初始化為非常小的值
for val in row59_arr[0]:
    # 有新的最大值出現
    if val > max_val:
        delta = val - max_val
        max_val = val
        
        shift_amount = delta >> 9
        # 四捨五入項保護：只有當位移大於 0 時才計算
        round_term = (1 << (shift_amount - 1)) if shift_amount > 0 else 0
        
        # 這裡會使用 Python 原生大整數運算，不會溢位
        mul = (running_sum * exp2_lut[delta & 0x1FF] + round_term) >> shift_amount
        running_sum = (mul >> 16) + 65536
    
    else:
        delta = max_val - val
        shift_amount = delta >> 9
        round_term = (1 << (shift_amount - 1)) if shift_amount > 0 else 0
        
        running_sum += (exp2_lut[delta & 0x1FF] + round_term) >> shift_amount
print(f"Final running sum: {running_sum}")
print(f"Final max value: {max_val} ")

