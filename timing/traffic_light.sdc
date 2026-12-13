# Clock definition
create_clock -name clk -period 10.0 [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.5 [get_clocks clk]

# Input and output delays
set_input_delay 1.0 -clock clk [get_ports reset]
set_output_delay 1.0 -clock clk [all_outputs]