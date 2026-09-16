
restoreDesign DBS/final.dat core

setAnalysisMode -cppr both -clockGatingCheck true -timeBorrowing true -useOutputPinCap true -sequentialConstProp false -timingSelfLoopsNoSkew false -enableMultipleDriveNet true -clkSrcPath true -warn true -usefulSkew true -analysisType onChipVariation -log true
saveNetlist Netlist/core_apr.v

setAnalysisMode -analysisType bcwc
write_sdf  -max_view av_func_mode_max -min_view av_func_mode_min -edges noedge -splitsetuphold -remashold -splitrecrem -min_period_edges none Netlist/core_apr.sdf

# setStreamOutMode -specifyViaName default -SEvianames false -virtualConnection false -uniquifyCellNamesPrefix false  -snapToMGrid false -textSize 1 -version 3
# streamOut Netlist/core.gds  -mapFile library/streamOut.map -merge {library/gds/tsmc13gfsg_fram.gds} -stripes 1 -units 1000 -mode ALL
#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "11_run_other.log"
set job_title "\[APR\] Other Finished!"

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
