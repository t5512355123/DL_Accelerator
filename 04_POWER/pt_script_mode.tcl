#PrimeTime Script
if {![info exists MODE]} { set MODE "int4_vsq" }
set power_enable_analysis TRUE
set power_analysis_mode time_based



# ======================================================================================
# Read files and link design
# ======================================================================================
read_file -format verilog  ../05_APR/Netlist/core_apr.v
current_design core
link
read_sdf -load_delay net ../05_APR/Netlist/core_apr.sdf

set input_fsdb "../06_POST/core_${MODE}.fsdb"
set output_txt "./Report/core_${MODE}_power.txt"
set wave_out   "temp_px_${MODE}.fsdb"

# 寫到不同的暫存檔
set_power_analysis_options -waveform_format fsdb -waveform_output $wave_out

# ======================================================================================
# Measure  power
# ======================================================================================
read_vcd -strip_path testbed/u_core $input_fsdb
update_power
report_power -hierarchy -levels 3 -verbose > $output_txt
report_power >> $output_txt

report_power -hierarchy -levels 3 -verbose
report_power 


#----------------------------------------------
# Sent email
#----------------------------------------------
set user_email "b10504072@ntu.edu.tw" ;
set job_title "\[Power\] ${MODE} Finished!"

# attach log file
if {[file exists $output_txt]} {
    exec echo "Power analysis completed. Please check the attachment." | mail -s "$job_title" -a $output_txt $user_email
    puts "Notification sent with $output_txt"
} else {
    exec echo "Power analysis completed. But syn.log was not found." | mail -s "$job_title (Log Missing)" $user_email
    puts "Log file not found, sent notification only."
}


#----------------------------------------------
# 刪除大型 FSDB 檔案以節省空間
#----------------------------------------------
if {[file exists $wave_out]} {
    file delete $wave_out
    puts "Temporary waveform $wave_out deleted."
}

if {[file exists $input_fsdb]} {
    file delete $input_fsdb
    puts "Input FSDB $input_fsdb deleted."
}

exit




