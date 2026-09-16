#PrimeTime Script
set power_enable_analysis TRUE
set power_analysis_mode time_based

# ======================================================================================
# Use as many threads as possible 自動偵測最大可用核心，並限制在 總數 -4 以內
# ======================================================================================
# set hw_cores [exec nproc]
# set reserved_cores 4
# set target_cores [expr $hw_cores - $reserved_cores]
# # 限制最高不超過 16，確保 License 正常
# if { $target_cores > 16 } {
#     set target_cores 16
# }
# set_host_options -max_cores $target_cores
# puts "PrimeTime will use $target_cores cores (Total: $hw_cores, Reserved: $reserved_cores)"


# ======================================================================================
# Read files and link design
# ======================================================================================
read_file -format verilog  ../05_APR/Netlist/core_apr.v
current_design core
link
read_sdf -load_delay net ../05_APR/Netlist/core_apr.sdf

# ======================================================================================
# Measure  power
# ======================================================================================
read_vcd  -strip_path testbed/u_core  ../06_POST/core.fsdb
update_power

report_power -hierarchy -levels 3 -verbose
report_power -hierarchy -levels 3 -verbose > ./Report/core_power.txt
report_power
report_power >> ./Report/core_power.txt
#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set log_file "./Report/core_power.txt"
set job_title "\[Power\] Finished!"

# attach log file
if {[file exists $log_file]} {
    exec echo "Power analysis completed. Please check the attachment." | mail -s "$job_title" -a $log_file $user_email
    puts "Notification sent with $log_file"
} else {
    exec echo "Power analysis completed. But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}

exit




