
# Load Nangate45 standard-cell library
read_liberty ~/tools/OpenSTA/test/nangate45/Nangate45_typ.lib

# Read technology-mapped netlist
read_verilog synthesis/traffic_light_nangate45.v

# Link the top-level design
link_design traffic_light_controller

# Read timing constraints
read_sdc timing/traffic_light.sdc

# Report maximum-delay timing paths
report_checks -path_delay max -format full_clock_expanded

# Report worst setup slack
report_worst_slack -max

# Report total negative slack
report_tns
