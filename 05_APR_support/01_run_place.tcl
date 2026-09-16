restoreDesign DBS/powerplan.dat core

createBasicPathGroups -expanded
get_path_groups
place_opt_design

saveDesign DBS/place core

# Timing analysis - setup only
redirect -quiet {set honorDomain [getAnalysisMode -honorClockDomains]} > /dev/null
timeDesign -preCTS -pathReports -drvReports -slackReports -numPaths 50 -prefix core_preCTS -outDir timingReports

#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "01_run_place.log"
set job_title "\[APR\] Place Finished!"

# attach log file
if {[file exists $log_file]} {
    exec echo "Job completed. Please check the attachment." | mail -s "$job_title" -a $log_file $user_email
    puts "Notification sent with $log_file"
} else {
    exec echo "Job completed. But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}

exit