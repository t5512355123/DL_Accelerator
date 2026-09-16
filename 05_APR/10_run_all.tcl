set user_email "b10504072@ntu.edu.tw" ;
set log_file "10_run_all.log"

# ================================================================================================
# 2. place
# ================================================================================================
restoreDesign DBS/powerplan.dat core
createBasicPathGroups -expanded
get_path_groups
place_opt_design

saveDesign DBS/place core

# ECO
setOptMode -fixCap true -fixTran true -fixFanoutLoad true
optDesign -preCTS
saveDesign DBS/place core

# Timing analysis - setup only
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -preCTS -pathReports -drvReports -slackReports -numPaths 50 -prefix core_preCTS -outDir timingReports

# Sent email
set job_title "\[APR\] Place Finished!"
 
# attach log file
if {[file exists $log_file]} {
    exec echo "\[APR\] Place Finished . Please check the attachment." | mail -s "$job_title" -a $log_file $user_email
    puts "Notification sent with $log_file"
} else {
    exec echo "\[APR\] Place . But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}

# ===============================================================================================
# 3. cts
# ===============================================================================================
update_constraint_mode -name func_mode -sdc_files design_data/core_cts.sdc
create_ccopt_clock_tree_spec -file ./ccopt.spec 
source ./ccopt.spec
ccopt_design -cts 

saveDesign DBS/cts core

# ECO - Setup
setOptMode -fixCap true -fixTran true -fixFanoutLoad true
optDesign -postCTS
saveDesign DBS/cts core

# ECO - Hold
setOptMode -fixCap true -fixTran true -fixFanoutLoad true
optDesign -postCTS -hold
saveDesign DBS/cts core

# Timing analysis - setup
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postCTS -pathReports -drvReports -slackReports -numPaths 50 -prefix core_postCTS -outDir timingReports

# Hold
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postCTS -hold -pathReports -slackReports -numPaths 50 -prefix core_postCTS -outDir timingReports

# Sent email
set job_title "\[APR\] cts Finished!"
 
# attach log file
if {[file exists $log_file]} {
    exec echo "\[APR\] cts Finished! . Please check the attachment." | mail -s "$job_title" -a $log_file $user_email
    puts "Notification sent with $log_file"
} else {
    exec echo "\[APR\] cts . But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}


# ===============================================================================================
# 4. Route
# ===============================================================================================
# add Tie Hi/Lo Cell
addTieHiLo -cell {TIEHI TIELO} -prefix LTIE

# Routing phase
setNanoRouteMode -quiet -routeInsertAntennaDiode 1
setNanoRouteMode -quiet -routeAntennaCellName ANTENNA
setNanoRouteMode -quiet -timingEngine {}
setNanoRouteMode -quiet -routeWithTimingDriven 1
setNanoRouteMode -quiet -routeWithSiDriven 1
setNanoRouteMode -quiet -routeTdrEffort 10
setNanoRouteMode -quiet -routeWithSiPostRouteFix 0
setNanoRouteMode -quiet -drouteStartIteration default
setNanoRouteMode -quiet -routeTopRoutingLayer default
setNanoRouteMode -quiet -routeBottomRoutingLayer default
setNanoRouteMode -quiet -drouteEndIteration default
setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -quiet -routeWithSiDriven true
setNanoRouteMode -drouteFixAntenna 1
routeDesign -globalDetail -viaOpt -wireOpt

# 移除舊的叉叉標誌
clearDrc
saveDesign DBS/route core

# ECO - Setup
setAnalysisMode -cppr both -clockGatingCheck true -timeBorrowing true -useOutputPinCap true -sequentialConstProp false -timingSelfLoopsNoSkew false -enableMultipleDriveNet true -clkSrcPath true -warn true -usefulSkew true -analysisType onChipVariation -log true
setOptMode -fixCap true -fixTran true -fixFanoutLoad true
optDesign -postRoute
saveDesign DBS/route core

# ECO - Hold
setAnalysisMode -cppr both -clockGatingCheck true -timeBorrowing true -useOutputPinCap true -sequentialConstProp false -timingSelfLoopsNoSkew false -enableMultipleDriveNet true -clkSrcPath true -warn true -usefulSkew true -analysisType onChipVariation -log true
setOptMode -fixCap true -fixTran true -fixFanoutLoad true
optDesign -postRoute -hold
saveDesign DBS/route core

# Timing analysis - setup
setAnalysisMode -cppr both -clockGatingCheck true -timeBorrowing true -useOutputPinCap true -sequentialConstProp false -timingSelfLoopsNoSkew false -enableMultipleDriveNet true -clkSrcPath true -warn true -usefulSkew true -analysisType onChipVariation -log true
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postRoute -pathReports -drvReports -slackReports -numPaths 50 -prefix core_postRoute -outDir timingReports

# Hold
setAnalysisMode -cppr both -clockGatingCheck true -timeBorrowing true -useOutputPinCap true -sequentialConstProp false -timingSelfLoopsNoSkew false -enableMultipleDriveNet true -clkSrcPath true -warn true -usefulSkew true -analysisType onChipVariation -log true
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postRoute -hold -pathReports -slackReports -numPaths 50 -prefix core_postRoute -outDir timingReports

# Sent email
set job_title "\[APR\] route Finished!"
 
# attach log file
if {[file exists $log_file]} {
    exec echo "\[APR\] route Finished! . Please check the attachment." | mail -s "$job_title" -a $log_file $user_email
    puts "Notification sent with $log_file"
} else {
    exec echo "\[APR\] route . But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}

# ===============================================================================================
# 5.final
# ===============================================================================================
addFiller -cell FILL1 FILL2 FILL4 FILL8 FILL16 FILL32 FILL64 -prefix FILLER
clearDrc
verify_drc
verifyConnectivity -type all -error 1000 -warning 50
verifyProcessAntenna -reportfile core.antenna.rpt -error 1000
saveNetlist Netlist/core_apr.v

saveDesign DBS/final core

setAnalysisMode -analysisType bcwc
write_sdf  -max_view av_func_mode_max -min_view av_func_mode_min -edges noedge -splitsetuphold -remashold -splitrecrem -min_period_edges none Netlist/core_apr.sdf

# setStreamOutMode -specifyViaName default -SEvianames false -virtualConnection false -uniquifyCellNamesPrefix false  -snapToMGrid false -textSize 1 -version 3
# streamOut Netlist/core.gds  -mapFile library/streamOut.map -merge {library/gds/tsmc13gfsg_fram.gds} -stripes 1 -units 1000 -mode ALL

report_area -depth 5        > ./Report/area_hierarchy.rpt
report_timing -max_path 5   > ./Report/timing_report.rpt
report_area -depth 5        
report_timing -max_path 5   
summaryReport -noHtml -outfile ./Report/summaryReport.rpt

analyzeFloorplan

# Sent email
set job_title "\[APR\] final Finished!"
 
# attach log file
if {[file exists $log_file]} {
    exec echo "\[APR\] final . Please check the attachment." | mail -s "$job_title" -a $log_file $user_email
    puts "Notification sent with $log_file"
} else {
    exec echo "\[APR\] final . But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}

exit