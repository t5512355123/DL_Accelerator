# =========================================
# Routing only (exactly as lab document)
# =========================================

restoreDesign DBS/cts.dat core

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

# Timing analysis - setup
setAnalysisMode -cppr both -clockGatingCheck true -timeBorrowing true -useOutputPinCap true -sequentialConstProp false -timingSelfLoopsNoSkew false -enableMultipleDriveNet true -clkSrcPath true -warn true -usefulSkew true -analysisType onChipVariation -log true
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postRoute -pathReports -drvReports -slackReports -numPaths 50 -prefix core_postRoute -outDir timingReports

# Hold
setAnalysisMode -cppr both -clockGatingCheck true -timeBorrowing true -useOutputPinCap true -sequentialConstProp false -timingSelfLoopsNoSkew false -enableMultipleDriveNet true -clkSrcPath true -warn true -usefulSkew true -analysisType onChipVariation -log true
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postRoute -hold -pathReports -slackReports -numPaths 50 -prefix core_postRoute -outDir timingReports

#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "06_run_route.log"
set job_title "\[APR\] Route Finished!"

set timestamp [clock format [clock seconds] -format {%m/%d %H:%M}]

# attach log file
if {[file exists $log_file]} {
    exec echo "Job completed . Please check the attachment." | mail -s "$job_title" -a $log_file $user_email
    puts "Notification sent with $log_file"
} else {
    exec echo "Job completed . But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}

exit
