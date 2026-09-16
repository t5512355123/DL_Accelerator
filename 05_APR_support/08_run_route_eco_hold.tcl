# =========================================
# Routing only (exactly as lab document)
# =========================================

restoreDesign DBS/route.dat core

# Run ECO 記得先設定CPPR 才可跑postRoute 的 ECO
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

#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "08_run_route_eco_hold.log"
set job_title "\[APR\] Route_eco_hold Finished!"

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
