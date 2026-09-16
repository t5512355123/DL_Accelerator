#PrimeTime Script
set power_enable_analysis TRUE
set power_analysis_mode time_based

read_file -format verilog  ../02_SYN/Netlist/core_syn.v
current_design core
link

read_sdf -load_delay net ../02_SYN/Netlist/core_syn.sdf


## Measure  power
#report_switching_activity -list_not_annotated -show_pin

read_vcd  -strip_path testbed/u_core  ../03_GATE/core.fsdb
update_power
report_power 
report_power > core.power




