# -------------------------------
# run after place
# -------------------------------
restoreDesign DBS/place.dat core


setOptMode -fixCap true -fixTran true -fixFanoutLoad true
optDesign -preCTS


saveDesign DBS/place core


#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "02_run_place_eco.log"
set job_title "\[APR\] Place_eco Finished!"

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