import pandas as pd
import io
import matplotlib.pyplot as plt
import seaborn as sns
from adjustText import adjust_text  # 導入自動調整套件

# ==========================================
# 1. 數據輸入區
# ==========================================
raw_data = """
Density INT4    INT4_VSQ    INT8
1       0.4042  0.4251      0.506
0.7     0.3844  0.406       0.457
0.5     0.3703  0.3896      0.4108
0.3     0.3548  0.3716      0.3635
0.1     0.3325  0.3475      0.3188
0       0.3141  0.3136      0.2982
"""

# ==========================================
# 2. 圖表設定區
# ==========================================
title = 'Power Consumption vs. Density (Auto-Adjust)'
x_label = 'Density'
y_label = 'Power (W)'
label_indices = [0, -1] # 想要標註的位置索引
invert_x = False  

# ==========================================
# 3. 繪圖與自動調整標籤
# ==========================================
df = pd.read_csv(io.StringIO(raw_data.strip()), sep='\s+')
sns.set_theme(style="whitegrid")
plt.figure(figsize=(10, 6))

markers = ['o', 's', '^', 'D']
data_columns = df.columns[1:]
texts = [] 
lines = [] # 新增：用來存放線條對象，讓標籤避開

for i, col in enumerate(data_columns):
    # 保存線條對象到 line
    line, = plt.plot(df[x_label], df[col], 
                     label=col, 
                     marker=markers[i % len(markers)], 
                     linewidth=2)
    lines.append(line) # 把線條對象存起來
    
    color = line.get_color()
    for idx in label_indices:
        x = df[x_label].iloc[idx]
        y = df[col].iloc[idx]
        
        # 先把標籤畫上去，存入 texts 串列
        t = plt.text(x, y, f'{y:.4f}', 
                     fontsize=10, 
                     fontweight='bold', 
                     color=color)
        texts.append(t)

# --- 核心功能優化 ---
adjust_text(texts, 
            add_objects=lines,        # 新增：告訴它要避開這些線條和標記點
            expand_points=(1.5, 1.5), # 新增：增加點周圍的避讓空間 (x, y 方向)
            expand_text=(1.2, 1.2),   # 新增：增加文字周圍的避讓空間
            force_points=0.5,         # 新增：強制避開點的力道
            only_move={'points':'y', 'text':'y'}, 
            arrowprops=dict(arrowstyle='->', color='gray', lw=0.5, alpha=0.6))

# 4. 細節調整
if invert_x: plt.gca().invert_xaxis()
plt.title(title, fontsize=16, fontweight='bold', pad=20)
plt.xlabel(x_label, fontsize=13)
plt.ylabel(y_label, fontsize=13)
plt.legend(frameon=True, loc='best')
plt.xticks(df[x_label])
plt.tight_layout()
plt.show()