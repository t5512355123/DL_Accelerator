
restoreDesign DBS/route.dat core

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

#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "09_run_final.log"
set job_title "\[APR\] Route_final Finished!"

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
