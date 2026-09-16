# Excluded Artifacts

本檔是公開 repository 的排除清單摘要；完整來源檔名與大小請以 pain_tree.tsv、local_tree.tsv 及來源資料夾為準。

## Pain

- /home/b10504072/01_DL_ACC/0LU.tar — 1,381,734,400 bytes；封存的完整 library / build tree。
- /home/b10504072/01_DL_ACC/02_SYN/Netlist/core_syn.sdf — 約 422.8 MB；由 synthesis 產生。
- /home/b10504072/01_DL_ACC/05_APR/Netlist/core_apr.sdf — 約 386.6 MB；由 APR 產生。
- /home/b10504072/01_DL_ACC/05_APR/DBS/ — APR database；含 core.route.gz 約 109.7 MB 與其他 generated database。
- /home/b10504072/01_DL_ACC/05_APR/library/ — PDK / standard-cell implementation data。

## Local

- C:\Users\zenbook\我的雲端硬碟\碩士班研究資料\01_Deep Learning Accelerator\大四上\ 內的重複 synthesis/APR netlist、SDF、database、波形、object/shared library 與 archive。
- C:\Users\zenbook\我的雲端硬碟\碩士班研究資料\01_Deep Learning Accelerator\PDF\ 下的研究參考 PDF；整理版 local tree 保留，Git 忽略其 PDF。
- 本機 大四上 的完整封存 zip / tar；它們不是可審查的 source-of-truth，避免重複與過大。

## Reuse policy

排除不代表遺失。需要重跑時，先以這份清單與兩份 tree manifest 找回原始 artifact，再依 docs/REPRODUCIBILITY.md 的 flow 順序執行。任何要公開新增的大檔，應先確認授權並使用 Git LFS。

