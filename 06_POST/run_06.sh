#!/bin/bash
# 如果沒輸入 $2 (CYCLE), 預設為 10.0
CYCLE=${2:-10.0}
# 如果沒輸入 $3 (M), 預設為 128
M=${3:-128}
# 如果沒輸入 $4 (K), 預設為 256
K=${4:-256}
# 如果沒輸入 $5 (N), 預設為 128
N=${5:-128}


vcs -f rtl_06.f -full64 -R -sverilog -debug_access+all +v2k +maxdelays -negdelay +neg_tchk \
    +define+SDF_POST \
    +define+$1 \
    +define+CYCLE=$CYCLE \
    +define+M=$M \
    +define+K=$K \
    +define+N=$N



#---------------------------------------------------------
# Sent email: Body Summary + Attachment (Bash Version)
#---------------------------------------------------------
# case "$1" in
#     "int4_vsq")
#         ATTACH_FILE="run_06_int4_vsq.log"
#         ;;
#     "int4")
#         ATTACH_FILE="run_06_int4.log"
#         ;;
#     "int8")
#         ATTACH_FILE="run_06_int8.log"
#         ;;
#     *)
#         # 如果 $1 不在上述名單中，可以設定一個預設值或是報錯
#         ATTACH_FILE="run_06_int4_vsq.log"
#         echo "Warning: Unknown mode '$1', using default log name: $ATTACH_FILE"
#         ;;
# esac
# USER_EMAIL="b10504072@ntu.edu.tw"
# JOB_TITLE="[Run 06 POST sim] ($1) mode"

# if [ -f "$ATTACH_FILE" ]; then
#     {
#         echo "Mode        : $1"
#         echo ""
#         echo ">>> Last 100 lines of $ATTACH_FILE <<<"
#         echo "----------------------------------------"
#         tail -n 100 "$ATTACH_FILE"
#         echo "----------------------------------------"
#         echo "(Full log is attached as $ATTACH_FILE)"
#     } | mail -s "$JOB_TITLE" -a "$ATTACH_FILE" "$USER_EMAIL"

#     echo "Notification sent to $USER_EMAIL (Summary + Attachment: $ATTACH_FILE)."
# else
#     echo "$ATTACH_FILE was not found." | mail -s "$JOB_TITLE (Log Missing)" "$USER_EMAIL"
#     echo "Log file $ATTACH_FILE not found, sent notification only."
# fi