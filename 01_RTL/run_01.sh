#!/bin/bash


# 如果沒輸入 $2 (CYCLE), 預設為 5.0
CYCLE=${2:-5.0}
# 如果沒輸入 $3 (M), 預設為 128
M=${3:-128}
# 如果沒輸入 $4 (K), 預設為 256
K=${4:-256}
# 如果沒輸入 $5 (N), 預設為 128
N=${5:-128}

vcs +vcs+lic+wait -f rtl_01.f -full64 -R -debug_access+all +v2k +notimingcheck -sverilog -debug_region+cell \
    +define+$1 \
    +define+CYCLE=$CYCLE \
    +define+M=$M \
    +define+K=$K \
    +define+N=$N
