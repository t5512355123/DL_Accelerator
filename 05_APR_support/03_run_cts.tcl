# -------------------------------
# run cts
# -------------------------------
restoreDesign DBS/place.dat core

update_constraint_mode -name func_mode -sdc_files design_data/core_cts.sdc
create_ccopt_clock_tree_spec -file ./ccopt.spec 
source ./ccopt.spec
ccopt_design -cts 

saveDesign DBS/cts core

# Timing analysis - setup
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postCTS -pathReports -drvReports -slackReports -numPaths 50 -prefix core_postCTS -outDir timingReports

# Hold
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -postCTS -hold -pathReports -slackReports -numPaths 50 -prefix core_postCTS -outDir timingReports


#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "03_run_cts.log"
set job_title "\[APR\] cts Finished!"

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