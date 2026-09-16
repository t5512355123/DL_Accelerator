#!/bin/bash

# --- 設定檔名 ---
SDC_FILE="core_dc.sdc"
LOG_FILE="syn.log"
BACKUP_FILE="${SDC_FILE}.bak"

# 1. 備份原始 SDC
if [ ! -f "$BACKUP_FILE" ]; then
    echo "Backing up original SDC to $BACKUP_FILE"
    cp $SDC_FILE $BACKUP_FILE
fi

# 2. 抓取初始週期
CURRENT_CYCLE=$(grep "set cycle" $SDC_FILE | head -n 1 | awk '{print $3}' | tr -d ';')

if [ -z "$CURRENT_CYCLE" ]; then
    echo "Error: Cannot find 'set cycle' in $SDC_FILE"
    exit 1
fi

echo "Starting Optimization V4. Initial cycle: $CURRENT_CYCLE ns"

# --- 主迴圈 ---
while true; do
    echo "========================================================"
    echo " Running Synthesis with Period: $CURRENT_CYCLE ns"
    echo "========================================================"

    # 執行 DC Shell
    dc_shell -f syn.tcl > $LOG_FILE 2>&1

    # --- 1. 顯示 Total Cell Area ---
    TOTAL_AREA=$(grep "Total cell area:" $LOG_FILE | awk '{print $NF}')
    echo "  -> [Summary] Total Cell Area: $TOTAL_AREA"

    # --- 2. 顯示完整 Hierarchical Area Table (修正截斷問題) ---
    echo "  -> [Area Detail] Hierarchical Report:"
    # 修改重點：
    # 結束條件改為 /^ *Total .*[0-9]/ 
    # 意思只有當 "Total" 後面這行有出現 "數字" 時，才把它當作結尾
    sed -n '/Hierarchical area distribution/,/^ *Total .*[0-9]/p' $LOG_FILE

    # --- 3. 檢查 Timing 並抓取 Slack 數值 ---
    VIOLATION_LINE=$(grep "slack.*(VIOLATED" $LOG_FILE)

    if [ ! -z "$VIOLATION_LINE" ]; then
        # 抓出 Slack 數值
        SLACK_VAL=$(echo "$VIOLATION_LINE" | awk '{print $NF}')
        
        echo "  -> [Timing] FAILED. Slack: $SLACK_VAL"
        
        # 計算新週期 (Current + 0.1)
        NEW_CYCLE=$(echo "$CURRENT_CYCLE + 0.1" | bc)
        
        echo "  -> Action: Relaxing clock. $CURRENT_CYCLE ns -> $NEW_CYCLE ns"
        
        # 修改 SDC
        sed -i "s/set cycle .*/set cycle $NEW_CYCLE;/" $SDC_FILE
        
        # 更新變數
        CURRENT_CYCLE=$NEW_CYCLE

    # 檢查是否 Pass (MET)
    elif grep -q "slack (MET)" $LOG_FILE; then
        MET_VAL=$(grep "slack (MET)" $LOG_FILE | awk '{print $NF}')
        
        echo "********************************************************"
        echo " SUCCESS! Timing Met at Period: $CURRENT_CYCLE ns"
        echo " Final Slack: $MET_VAL"
        echo " Final Area : $TOTAL_AREA"
        echo "********************************************************"
        break
    else
        echo "Error: Could not determine timing status. Check $LOG_FILE."
    fi
done


#---------------------------------------------------------
# Sent email: Body Summary + Attachment (Bash Version)
#---------------------------------------------------------
USER_EMAIL="b10504072@ntu.edu.tw"
ATTACH_FILE="auto_syn.log"
TIMESTAMP=$(date "+%m/%d %H:%M")

if [ ! -z "$TOTAL_AREA" ]; then
    JOB_TITLE="\[Auto Synthesis\] Finished! Cycle=${CURRENT_CYCLE}ns, Area=${TOTAL_AREA}"
else
    JOB_TITLE="\[Auto Synthesis\] Finished! Cycle=${CURRENT_CYCLE}ns"
fi

if [ -f "$ATTACH_FILE" ]; then
    {
        echo "========================================"
        echo "   Synthesis Job Summary"
        echo "========================================"
        echo "Finish Time : $TIMESTAMP"
        echo "Final Cycle : $CURRENT_CYCLE ns"
        echo "Total Area  : $TOTAL_AREA"
        echo "Directory   : $(pwd)"
        echo ""
        echo ">>> Last 100 lines of $ATTACH_FILE <<<"
        echo "----------------------------------------"
        tail -n 100 "$ATTACH_FILE"
        echo "----------------------------------------"
        echo "(Full log is attached as $ATTACH_FILE)"
    } | mail -s "$JOB_TITLE" -a "$ATTACH_FILE" "$USER_EMAIL"

    echo "Notification sent to $USER_EMAIL (Summary + Attachment)."
else
    echo "Job completed at $TIMESTAMP, but $ATTACH_FILE was not found." | mail -s "$JOB_TITLE (Log Missing)" "$USER_EMAIL"
    echo "Log file not found, sent notification only."
fi


exit 1