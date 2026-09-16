//----------------------------------------------
// 羅元伽 B10504072 電機四 的盧奕璋老師專題 README
// 在 231 工作站上執行
//----------------------------------------------
1. 請先解壓縮檔案
unzip b10504072_final.zip
2. 執行下列指令

//------------------------------
// RTL Simulation, 
// 我使用nohup 讓他在背景跑,
// 並且輸出log檔案, 
// 便可以在終端機使用 tail -f 來觀看模擬進度,
// 或是直接點開 log 檔案觀看模擬進度.
//------------------------------
cd b10504072_final
cd Lu_research
cd 01_RTL
chmod u+x run_01.sh
nohup ./run_01.sh >&! run_01.log &
tail -f run_01.log


//------------------------------
// SYNTHESIS
//------------------------------
cd b10504072_final
cd Lu_research
cd 02_SYN
nohup dc_shell -f syn.tcl >&! syn.log &
tail -f syn.log

//------------------------------
// GATE Simulation
//------------------------------
cd b10504072_final
cd Lu_research
cd 03_GATE
chmod u+x run_02.sh
nohup ./run_02.sh >&! run_02.log &
tail -f run_02.log


//------------------------------
// Power 
// 在跑power之前, 需要先跑完GATE模擬所產生的 fsdb 檔案
//------------------------------
cd b10504072_final
cd Lu_research
cd 04_POWER
chmod u+x ../03_GATE/core.fsdb
//需要先 source 231工作站的 primetime 環境
source /usr/cad/synopsys/CIC/primetime.cshrc
source license.cshrc
nohup pt_shell -f pt_script.tcl | tee pt_power.log &
tail -f pt_power.log

//------------------------------
// APR stimulation
//------------------------------
cd b10504072_final
cd Lu_research
cd 06_POST
chmod u+x run_03.sh
nohup ./run_03.sh >&! run_03.log &
tail -f run_03.log