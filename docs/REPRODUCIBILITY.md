# Reproducibility

## Supported environment

目前的完整 flow 需要 pain 上的 Linux、學校 EDA license、TSMC/CBDK 13 nm 相關 timing model 與 standard-cell library。repository 只保存可分享的 RTL、scripts、vectors、關鍵 netlist、reports 與 logs；PDK/library、APR database 與所有大型 generated artifact 不放入 GitHub，詳見 ARTIFACT_POLICY.md。

目前整理後的 pain 工作路徑預期為：

~~~text
/home/b10504072/01__DL_Accelerator_git/
~~~

## Clean checkout

在具備 Git LFS 的環境取得 repository，並確認 LFS 對象已下載：

~~~bash
git clone <repository-url> 01__DL_Accelerator_git
cd 01__DL_Accelerator_git
git lfs pull
~~~

若環境沒有 Git LFS，仍可讀取文字與一般檔案，但 02_SYN/Netlist/core_syn.v、05_APR/Netlist/core_apr.v 與 APR 輔助影片可能只取得 pointer。

## Flow order

| Order | Directory | Entry point | Main output |
|---:|---|---|---|
| 0 | 00_TESTBED/ | vectors + testbed.v | golden / input data |
| 1 | 01_RTL/ | run_01.sh | RTL simulation result |
| 2 | 02_SYN/ | auto_syn.sh | core_syn.v、area/timing reports |
| 3 | 03_GATE/ | run_03.sh | gate-level setup |
| 4 | 04_POWER/ | pt_script_mode.tcl | INT4 / INT4_VSQ / INT8 power |
| 5 | 05_APR/ | 10_run_all.tcl | placement、CTS、route、physical reports |
| 6 | 06_POST/ | run_06.sh | post-layout functional logs |

各 script 可能含有原始工作站的絕對路徑；重跑前先用 rg 搜尋 /home/、library、corner 與 license 設定，改成目前環境的有效路徑，並把 command、commit、corner、mode、timestamp 寫入實驗紀錄。

## Expected evidence

- clock constraint：6.25 ns，對應 160 MHz。
- post-layout logs：06_POST/run_06_int4.log、run_06_int4_vsq.log、run_06_int8.log。
- APR physical checks：05_APR/core.geom.rpt、core.conn.rpt、core.antenna.rpt。
- APR timing summaries：05_APR/timingReports/core_postRoute.summary.gz 與 core_postRoute_hold.summary.gz。
- APR timing 結論：上面兩份 postRoute summary，setup/hold 都是 0 violating path。05_APR/Report/timing_report.rpt 是切到 bcwc（為 write_sdf）之後的 report_timing，會顯示 5 條負 slack path，不是 sign-off 設定。

## Verification discipline

1. 每次 run 先記下 Git commit 與 test-vector 目錄 hash。
2. 分開保存 RTL、gate-level、post-layout 的 log，不覆蓋前一次結果。
3. 對 warning 分類：library/SDF annotation、空 $readmem filename、timing violation、未連接 port 不要混成一個「pass/fail」欄位。
4. 對 softmax 報告同時保存錯誤數、比較分母、error rate、large-error count 與允許門檻；不要只保存最後的 pass 字串。
5. APR sign-off 必須同時保存 analysis view、corner、WNS、TNS、violating path count 與詳細 path report。

